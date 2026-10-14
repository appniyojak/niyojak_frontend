import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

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

  /// Writes: keep as a draft and retry later. (4xx are NOT drafted, since the server rejected them.)
  bool get shouldStageAsDraft => isNetwork || type == ApiErrorType.server;

  bool get _retryable => type == ApiErrorType.timeout || (type == ApiErrorType.server && const {502, 503, 504}.contains(statusCode));

  @override
  String toString() => 'ApiException($type, $statusCode): $message';
}

class ApiClient {
  ApiClient({
    String baseUrl = '',
    required this.isBlocked, // network.isBlocked (offline or server unreachable)
    required this.confirmReachable, // network.confirmReachable
    this.tokenProvider,
    this.onUnauthorized,
  }) {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Content-Type': 'application/json', 'Accept': '*/*'},
      validateStatus: (s) => s != null && s >= 200 && s < 300,
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Cached status says we can't reach the server: re-confirm (rate-limited), then fail fast.
        if (isBlocked() && !await confirmReachable()) {
          return handler.reject(DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const SocketException('No connection'),
          ));
        }
        final token = await tokenProvider?.call();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseBody: false,
      ));
    }
  }

  final bool Function() isBlocked;
  final Future<bool> Function() confirmReachable;
  final FutureOr<String?> Function()? tokenProvider;
  final void Function()? onUnauthorized;
  late final Dio _dio;

  /// GETs retry twice by default; POSTs don't (a timed-out POST may have been processed).
  /// Your POST-based list reads are safe to retry: pass retries: 2 for those.
  Future<Map<String, dynamic>> get(String url, {Map<String, dynamic>? query, CancelToken? cancelToken, int retries = 2}) =>
      _run(() => _dio.get(url, queryParameters: query, cancelToken: cancelToken), retries);

  Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body, {CancelToken? cancelToken, int retries = 0}) => _run(() => _dio.post(url, data: body, cancelToken: cancelToken), retries);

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
      return _dio.post(url,
          data: form,
          cancelToken: cancelToken,
          onSendProgress: onProgress,
          options: Options(
            contentType: 'multipart/form-data',
            sendTimeout: const Duration(minutes: 2),
            receiveTimeout: const Duration(minutes: 2),
          ));
    }, 0);
  }

  Future<Map<String, dynamic>> _run(Future<Response> Function() call, int retries) async {
    var attempt = 0;
    while (true) {
      try {
        return _parse(await call());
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

  Map<String, dynamic> _parse(Response res) {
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
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {'data': data}; // top-level list etc.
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
