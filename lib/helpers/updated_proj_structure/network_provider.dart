import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../static_data.dart' as Statics;
import 'sync_manager.dart';

enum NetStatus { unknown, offline, serverUnreachable, slow, good }

class NetworkProvider extends ChangeNotifier with WidgetsBindingObserver {
  static NetworkProvider? _instance;

  static NetworkProvider get instance => _instance ??= NetworkProvider()..start();

  NetworkProvider({
    this.healthUrl = Statics.hearlthUrl,
    this.slowThreshold = const Duration(seconds: 3),
    this.showToasts = true,
    this.disconnectedMessage = 'Internet not available',
    this.reconnectedMessage = 'Back online',
  }) {
    _instance = this;
    // Uses default public endpoints (Google, Cloudflare, etc.)
    // Safe for IPv6, fast, lightweight, and native to iOS & Android.
    _connection = InternetConnection();
  }

  final String? healthUrl;
  final Duration slowThreshold;
  final bool showToasts;
  final String disconnectedMessage;
  final String reconnectedMessage;

  late final InternetConnection _connection;

  // validateStatus: true → any HTTP answer counts as "server reachable"
  final _ping = Dio(BaseOptions(validateStatus: (_) => true));
  final _reconnected = StreamController<void>.broadcast();

  StreamSubscription? _sub;
  Timer? _debounceTimer;
  Future<void>? _inflight;
  DateTime? _lastChecked;
  NetStatus _status = NetStatus.unknown;
  int _slowStreak = 0;
  bool _started = false;
  bool _isFirstCheck = true;
  bool _disposed = false;

  NetStatus get status => _status;

  bool get isOffline => _status == NetStatus.offline;

  bool get isSlow => _status == NetStatus.slow;

  /// True only when we KNOW requests can't succeed. `unknown` is optimistic: just try.
  bool get isBlocked => _status == NetStatus.offline || _status == NetStatus.serverUnreachable;

  /// Fires when we go from offline/server-down back to reachable → trigger draft sync here.
  Stream<void> get onReconnected => _reconnected.stream;

  Future<void> start() async {
    if (_started || _disposed) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    debugPrint('[NetworkProvider] start() initialized with healthUrl: $healthUrl');

    // 100% Event-driven: no continuous polling timer.
    // Debounce by 600ms so Wi-Fi <-> Mobile Data handovers don't produce false toasts.
    _sub = _connection.onStatusChange.listen((status) {
      debugPrint('[NetworkProvider] OS Network event: $status');
      _debounceTimer?.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 600), () {
        refresh();
      });
    });

    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check once when the app returns to foreground.
      refresh();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // Prevent pending timers from executing while transitioning to background
      _debounceTimer?.cancel();
    }
  }

  /// All callers share one in-flight check → no overlapping / out-of-order results.
  Future<void> refresh() => _inflight ??= _check().whenComplete(() => _inflight = null);

  /// Used by ApiClient. Re-checks only if the cached result is older than [maxAge],
  /// so repeated offline requests fall back to local data instantly.
  Future<bool> confirmReachable({Duration maxAge = const Duration(seconds: 5)}) async {
    final last = _lastChecked;
    if (last == null || DateTime.now().difference(last) > maxAge) await refresh();
    return !isBlocked;
  }

  Future<void> _check() async {
    final hasInternet = await _connection.hasInternetAccess;
    if (_disposed) return;

    if (!hasInternet) {
      _slowStreak = 0;
      return _set(NetStatus.offline);
    }

    // If no custom health URL provided, device has internet -> good
    if (healthUrl == null || healthUrl!.trim().isEmpty) {
      _slowStreak = 0;
      return _set(NetStatus.good);
    }

    var next = await _probeServer();
    if (_disposed) return;

    // Hysteresis: need 2 slow readings in a row before showing "slow"
    if (next == NetStatus.slow) {
      _slowStreak++;
      if (_slowStreak < 2 && _status == NetStatus.good) next = NetStatus.good;
    } else {
      _slowStreak = 0;
    }
    _set(next);
  }

  Future<NetStatus> _probeServer() async {
    if (healthUrl == null || healthUrl!.trim().isEmpty) return NetStatus.good;
    final sw = Stopwatch()..start();
    try {
      final res = await _ping.head(
        healthUrl!,
        options: Options(
          sendTimeout: const Duration(seconds: 4),
          receiveTimeout: const Duration(seconds: 4),
        ),
      );
      debugPrint('[NetworkProvider] probeServer ($healthUrl) => status: ${res.statusCode} in ${sw.elapsedMilliseconds}ms');
      if ((res.statusCode ?? 0) >= 500) return NetStatus.serverUnreachable;
      return sw.elapsed > slowThreshold ? NetStatus.slow : NetStatus.good;
    } on DioException catch (e) {
      debugPrint('[NetworkProvider] probeServer DioException: ${e.type} (${e.message})');
      final timedOut = e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.sendTimeout;
      return timedOut ? NetStatus.slow : NetStatus.serverUnreachable;
    } catch (e) {
      debugPrint('[NetworkProvider] probeServer Exception: $e');
      return NetStatus.serverUnreachable;
    }
  }

  void _set(NetStatus next) {
    _lastChecked = DateTime.now();
    if (_disposed || next == _status) return;

    final oldStatus = _status;
    _status = next;
    debugPrint('[NetworkProvider] Status updated: $oldStatus -> $next (isFirstCheck: $_isFirstCheck)');

    final wasOffline = oldStatus == NetStatus.offline || oldStatus == NetStatus.serverUnreachable;
    final isNowOnline = next == NetStatus.good || next == NetStatus.slow;
    final isNowOffline = next == NetStatus.offline;

    if (wasOffline && isNowOnline) {
      _reconnected.add(null);
      debugPrint('[NetworkProvider] Reconnected! Triggering SyncManager.syncAllParallel()...');
      unawaited(SyncManager.syncAllParallel());
    }

    // Suppress toasts on the very first cold-start check
    if (_isFirstCheck) {
      _isFirstCheck = false;
      notifyListeners();
      if (isNowOnline) {
        debugPrint('[NetworkProvider] Startup online check passed. Triggering SyncManager.syncAllParallel()...');
        unawaited(SyncManager.syncAllParallel());
      }
      return;
    }

    if (showToasts) {
      final wasOnline = oldStatus == NetStatus.good || oldStatus == NetStatus.slow;
      if (wasOnline && isNowOffline) {
        _showToast(
          disconnectedMessage,
          backgroundColor: const Color(0xFFD32F2F), // Red 700
        );
      } else if (oldStatus == NetStatus.offline && isNowOnline) {
        _showToast(
          reconnectedMessage,
          backgroundColor: const Color(0xFF2E7D32), // Green 800
        );
      }
    }

    notifyListeners();
  }

  void _showToast(String message, {Color? backgroundColor}) {
    try {
      Fluttertoast.cancel();
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 2,
        backgroundColor: backgroundColor ?? const Color(0xFF212121),
        textColor: Colors.white,
        fontSize: 14.0,
      );
    } catch (e) {
      debugPrint('[NetworkProvider] showToast error: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _debounceTimer?.cancel();
    _ping.close();
    _reconnected.close();
    if (_instance == this) {
      _instance = null;
    }
    super.dispose();
  }
}
