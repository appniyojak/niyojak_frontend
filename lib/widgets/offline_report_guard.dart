import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../helpers/updated_proj_structure/network_provider.dart';

/// Wraps report screens to provide a frosted-glass blur lock screen when offline,
/// instead of displaying a blank or broken view.
///
/// Features:
/// - Real-time network monitoring via [NetworkProvider].
/// - Elegant frosted glass blur overlay with a central lock icon.
/// - Multilingual text (English, Marathi, Hindi).
/// - Manual "Retry Connection" button.
/// - Auto-unlocks and auto-refreshes via [onRetry] when connection is restored.
/// - Optional top warning banner for slow connections.
class OfflineReportGuard extends StatefulWidget {
  const OfflineReportGuard({
    super.key,
    required this.child,
    this.onRetry,
    this.customTitle,
    this.customMessage,
    this.showSlowWarning = true,
  });

  /// The underlying report screen content (filters, charts, tables)
  final Widget child;

  /// Callback to re-run the search or report fetch when internet returns or Retry is pressed
  final Future<void> Function()? onRetry;

  final String? customTitle;
  final String? customMessage;
  final bool showSlowWarning;

  @override
  State<OfflineReportGuard> createState() => _OfflineReportGuardState();
}

class _OfflineReportGuardState extends State<OfflineReportGuard> {
  bool _isRetrying = false;
  StreamSubscription? _reconnectSub;

  @override
  void initState() {
    super.initState();
    // Auto-refresh the report when internet connection returns
    _reconnectSub = NetworkProvider.instance.onReconnected.listen((_) {
      if (mounted && widget.onRetry != null) {
        widget.onRetry!();
      }
    });
  }

  @override
  void dispose() {
    _reconnectSub?.cancel();
    super.dispose();
  }

  String _getTitle() {
    if (widget.customTitle != null) return widget.customTitle!;
    final lang = Statics.userDetails['languagePreference']?.toString();
    switch (lang) {
      case 'Hindi':
        return 'लाइव रिपोर्ट लॉक है';
      case 'Marathi':
        return 'थेट अहवाल लॉक केला आहे';
      case 'English':
      default:
        return 'Live Report Locked';
    }
  }

  String _getMessage() {
    if (widget.customMessage != null) return widget.customMessage!;
    final lang = Statics.userDetails['languagePreference']?.toString();
    switch (lang) {
      case 'Hindi':
        return 'इस रिपोर्ट को देखने के लिए इंटरनेट कनेक्शन आवश्यक है। कृपया इंटरनेट चालू करें।';
      case 'Marathi':
        return 'हा थेट अहवाल पाहण्यासाठी इंटरनेट कनेक्शन आवश्यक आहे. कृपया इंटरनेट सुरू करा.';
      case 'English':
      default:
        return 'An active internet connection is required to generate and view this live report.';
    }
  }

  String _getRetryLabel() {
    final lang = Statics.userDetails['languagePreference']?.toString();
    switch (lang) {
      case 'Hindi':
        return 'पुनः प्रयास करें';
      case 'Marathi':
        return 'पुन्हा प्रयत्न करा';
      case 'English':
      default:
        return 'Retry Connection';
    }
  }

  Future<void> _handleRetry() async {
    setState(() => _isRetrying = true);
    await NetworkProvider.instance.refresh();
    if (!NetworkProvider.instance.isBlocked && widget.onRetry != null) {
      await widget.onRetry!();
    }
    if (mounted) setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final network = context.watch<NetworkProvider>();
    final isBlocked = !network.isBlocked;
    final isSlow = network.isSlow;

    return Stack(
      children: [
        // 1. The underlying report content
        widget.child,

        // 2. Slow Connection Non-Intrusive Top Banner (when connected but slow)
        if (!isBlocked && isSlow && widget.showSlowWarning)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.shade800.withOpacity(0.92),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.speed_rounded, size: 16, color: Colors.white),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Slow connection — live report data may take longer to load',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // 3. Frosted Glass Blur & Lock Overlay (when offline)
        IgnorePointer(
          ignoring: !isBlocked,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 350),
            opacity: isBlocked ? 1.0 : 0.0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.black.withOpacity(0.35),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 380),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Lock Icon with glowing background ring
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.amber.shade50,
                              border: Border.all(color: Colors.amber.shade200, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.amber.withOpacity(0.25),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.lock_outline_rounded,
                              size: 42,
                              color: Colors.amber.shade900,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Title
                          Text(
                            _getTitle(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF212121),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Description
                          Text(
                            _getMessage(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Retry Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              elevation: 2,
                            ),
                            onPressed: _isRetrying ? null : _handleRetry,
                            icon: _isRetrying
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.refresh_rounded, size: 20),
                            label: Text(
                              _getRetryLabel(),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
