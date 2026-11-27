import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../static_data.dart' as Statics;
import 'network_provider.dart';

enum ApiErrorType {
  noConnection,
  timeout,
  cancelled,
  unauthorized,
  forbidden,
  notFound,
  client, // other 4xx (validation etc.)
  server, // 5xx
  parse, // 2xx but body isn't valid JSON (captive portal, proxy page)
  businessError, // Backend returned 200 HTTP, but payload contains logical failure
  unknown,
}

class ApiException implements Exception {
  ApiException(this.type, this.message, {this.statusCode, this.body});

  final ApiErrorType type;
  final String message;
  final int? statusCode;
  final dynamic body;

  bool get isNetwork => type == ApiErrorType.noConnection || type == ApiErrorType.timeout;

  bool get isCancelled => type == ApiErrorType.cancelled;

  /// Reads: show saved local data instead.
  bool get shouldFallBackToLocal => isNetwork || type == ApiErrorType.server || type == ApiErrorType.parse;

  /// Writes: keep as a draft and retry later. (4xx and business validation errors are NOT drafted, since the server rejected them.)
  bool get shouldStageAsDraft => isNetwork || type == ApiErrorType.server;

  bool get _retryable => type == ApiErrorType.timeout || (type == ApiErrorType.server && const {502, 503, 504}.contains(statusCode));

  @override
  String toString() => 'ApiException($type, $statusCode): $message';
}

/// Helper to handle inconsistent backend responses:
/// In Niyojak backend, status can be 'Success', '200', 200, 1, '1', true, 'true', 'Failed', '0', 0, false, etc.
class ApiResponseHelper {
  /// Evaluates whether a backend status indicates success.
  /// Handles 'Success', '200', 200, 1, '1', true, 'true', 'ok' (case-insensitive).
  /// If status is null (e.g. raw object or list returned with HTTP 200), defaults to true.
  static bool isSuccess(dynamic status) {
    if (status == null) return true;
    if (status is bool) return status;
    if (status is num) return status == 1 || status == 200;
    final s = status.toString().trim().toLowerCase();
    return s == 'success' || s == '200' || s == '1' || s == 'true' || s == 'ok';
  }

  /// Evaluates whether a backend status explicitly indicates failure.
  /// Handles 'Failed', 'Error', 0, '0', false, 'false', 'failure', 400, 500, etc.
  static bool isFailure(dynamic status) {
    if (status == null) return false;
    if (status is bool) return !status;
    if (status is num) return status == 0 || status == 400 || status == 500;
    final s = status.toString().trim().toLowerCase();
    return s == 'failed' || s == 'error' || s == '0' || s == 'false' || s == 'failure';
  }

  /// Extracts message from varied backend response structures
  static String? extractMessage(dynamic data) {
    if (data is Map) {
      return data['Message']?.toString() ??
          data['message']?.toString() ??
          data['Msg']?.toString() ??
          data['msg']?.toString() ??
          data['Error']?.toString() ??
          data['error']?.toString() ??
          data['Status']?.toString();
    }
    if (data is String) return data;
    return null;
  }
}

/// Strongly-typed response container
class ApiResponse<T> {
  final bool isSuccess;
  final String? message;
  final dynamic rawStatus;
  final T? data;
  final dynamic rawData;
  final int? httpStatusCode;

  const ApiResponse({
    required this.isSuccess,
    this.message,
    this.rawStatus,
    this.data,
    this.rawData,
    this.httpStatusCode,
  });
}

class ApiClient {
  static ApiClient? _instance;

  /// Default singleton initialized with dynamic baseUrlProvider and NetworkProvider
  static ApiClient get instance => _instance ??= ApiClient(
        baseUrlProvider: () => Statics.baseUrlAPI,
        isBlocked: () => NetworkProvider.instance.isBlocked,
        confirmReachable: () => NetworkProvider.instance.confirmReachable(),
      );

  ApiClient({
    String baseUrl = '',
    this.baseUrlProvider,
    required this.isBlocked, // network.isBlocked (offline or server unreachable)
    required this.confirmReachable, // network.confirmReachable
    this.tokenProvider,
    this.onUnauthorized,
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      // No client-side timeouts — allow slow server responses to complete naturally
      headers: {'Content-Type': 'application/json', 'Accept': '*/*'},
      validateStatus: (s) => s != null && s >= 200 && s < 300,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Resolve dynamic baseUrl if target URL is relative and baseUrl is empty
        if (!options.uri.isAbsolute && (options.baseUrl.isEmpty)) {
          final dynBase = baseUrlProvider?.call();
          if (dynBase != null && dynBase.isNotEmpty) {
            options.baseUrl = dynBase;
          }
        }

        // Cached status says we can't reach the server: re-confirm (rate-limited), then fail fast.
        if (isBlocked() && !await confirmReachable()) {
          return handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const SocketException('No connection'),
          ));
        }
        final token = await tokenProvider?.call();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseBody: false,
        responseHeader: false,
      ));
    }
  }

  final String Function()? baseUrlProvider;
  final bool Function() isBlocked;
  final Future<bool> Function() confirmReachable;
  final FutureOr<String?> Function()? tokenProvider;
  final void Function()? onUnauthorized;
  late final Dio _dio;

  /// GETs retry twice by default; POSTs don't (a timed-out POST may have been processed).
  Future<Map<String, dynamic>> get(
    String url, {
    Map<String, dynamic>? query,
    CancelToken? cancelToken,
    int retries = 2,
  }) =>
      _run(() => _dio.get(url, queryParameters: query, cancelToken: cancelToken), retries);

  /// Standard POST returning decoded Map
  Future<Map<String, dynamic>> post(
    String url,
    dynamic body, {
    CancelToken? cancelToken,
    int retries = 0,
  }) =>
      _run(() => _dio.post(url, data: body, cancelToken: cancelToken), retries);

  /// Typed POST returning custom decoded model
  Future<T> postTyped<T>(
    String url,
    dynamic body, {
    required T Function(dynamic data) decoder,
    CancelToken? cancelToken,
    int retries = 0,
  }) async {
    final raw = await _runRaw(() => _dio.post(url, data: body, cancelToken: cancelToken), retries);
    return decoder(raw);
  }

  /// Typed GET returning custom decoded model
  Future<T> getTyped<T>(
    String url, {
    Map<String, dynamic>? query,
    required T Function(dynamic data) decoder,
    CancelToken? cancelToken,
    int retries = 2,
  }) async {
    final raw = await _runRaw(() => _dio.get(url, queryParameters: query, cancelToken: cancelToken), retries);
    return decoder(raw);
  }

  /// Standard PUT
  Future<Map<String, dynamic>> put(
    String url,
    dynamic body, {
    CancelToken? cancelToken,
    int retries = 0,
  }) =>
      _run(() => _dio.put(url, data: body, cancelToken: cancelToken), retries);

  /// Standard DELETE
  Future<Map<String, dynamic>> delete(
    String url, {
    dynamic body,
    CancelToken? cancelToken,
    int retries = 0,
  }) =>
      _run(() => _dio.delete(url, data: body, cancelToken: cancelToken), retries);

  /// [files] = { formFieldName: localFilePath }. Never auto-retried.
  Future<Map<String, dynamic>> multipart(
    String url, {
    Map<String, dynamic> fields = const {},
    Map<String, String> files = const {},
    CancelToken? cancelToken,
    void Function(int sent, int total)? onProgress,
  }) async {
    // Build inside the closure so the file stream is fresh on every attempt
    return _run(() async {
      final form = FormData.fromMap(fields);
      for (final e in files.entries) {
        form.files.add(MapEntry(e.key, await MultipartFile.fromFile(e.value)));
      }
      return _dio.post(
        url,
        data: form,
        cancelToken: cancelToken,
        onSendProgress: onProgress,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
    }, 0);
  }

  Future<Map<String, dynamic>> _run(Future<Response> Function() call, int retries) async {
    final parsed = await _runRaw(call, retries);
    if (parsed is Map<String, dynamic>) return parsed;
    if (parsed is Map) return Map<String, dynamic>.from(parsed);
    return {'data': parsed};
  }

  Future<dynamic> _runRaw(Future<Response> Function() call, int retries) async {
    var attempt = 0;
    while (true) {
      try {
        final res = await call();
        return _parseRaw(res);
      } on DioException catch (e) {
        final err = _map(e);
        // Cache said "good" but the request failed on the network: re-check status now
        if (err.isNetwork) unawaited(confirmReachable());
        if (attempt >= retries || !err._retryable) throw err;
        attempt++;
        await Future.delayed(Duration(milliseconds: 500 * (1 << attempt))); // 1s, 2s, ...
      }
    }
  }

  dynamic _parseRaw(Response res) {
    var data = res.data;
    if (data is String) {
      if (data.trim().isEmpty) return {};
      try {
        data = jsonDecode(data);
      } catch (_) {
        throw ApiException(ApiErrorType.parse, 'Response was not valid JSON', statusCode: res.statusCode);
      }
    }
    if (data == null) return {}; // 204 No Content
    return data;
  }

  ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(ApiErrorType.timeout, 'Request timed out');
      case DioExceptionType.connectionError:
        return ApiException(ApiErrorType.noConnection, 'No connection');
      case DioExceptionType.cancel:
        return ApiException(ApiErrorType.cancelled, 'Cancelled');
      case DioExceptionType.badCertificate:
        return ApiException(ApiErrorType.unknown, 'Certificate error');
      case DioExceptionType.badResponse:
        {
          final code = e.response?.statusCode ?? 0;
          final type = code == 401
              ? ApiErrorType.unauthorized
              : code == 403
                  ? ApiErrorType.forbidden
                  : code == 404
                      ? ApiErrorType.notFound
                      : code >= 500
                          ? ApiErrorType.server
                          : ApiErrorType.client;
          if (type == ApiErrorType.unauthorized) onUnauthorized?.call();
          return ApiException(type, 'Server responded $code', statusCode: code, body: e.response?.data);
        }
      case DioExceptionType.unknown:
        return e.error is SocketException ? ApiException(ApiErrorType.noConnection, 'No connection') : ApiException(ApiErrorType.unknown, e.message ?? 'Unknown error');
    }
  }
}
