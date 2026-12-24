import 'dart:io' show IOException;

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/exceptions.dart';

class HttpHelper {
  HttpHelper(this._dio);

  final Dio _dio;

  static BaseOptions _baseOptions() {
    return BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: <String, Object?>{
        Headers.acceptHeader: 'application/json',
        Headers.contentTypeHeader: 'application/json',
      },
    );
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    for (int attempt = 0; ; attempt++) {
      try {
        return await _dio.get<dynamic>(
          path,
          queryParameters: queryParameters,
          options: options,
        );
      } on DioException catch (error) {
        if (attempt >= _retryDelays.length || !isTransient(error)) rethrow;
        await Future<void>.delayed(_retryDelays[attempt]);
      }
    }
  }

  static const List<Duration> _retryDelays = <Duration>[
    Duration(milliseconds: 600),
    Duration(milliseconds: 1500),
  ];

  /// True when the connection dropped before any answer came, e.g. the phone
  /// switched network or the app left the screen mid-request. Reads are safe
  /// to repeat then. Offline, server errors and timeouts are not retried.
  static bool isTransient(DioException error) {
    if (error.response != null) return false;
    if (error.error is NoInternetException) return false;
    return error.type == DioExceptionType.connectionError ||
        (error.type == DioExceptionType.unknown && error.error is IOException);
  }

  Future<Response<dynamic>> post(
    String path, {
    Object? data,
    Options? options,
  }) {
    return _dio.post<dynamic>(path, data: data, options: options);
  }

  Future<Response<dynamic>> put(String path, {Object? data, Options? options}) {
    return _dio.put<dynamic>(path, data: data, options: options);
  }

  Future<Response<dynamic>> delete(
    String path, {
    Object? data,
    Options? options,
  }) {
    return _dio.delete<dynamic>(path, data: data, options: options);
  }

  static Dio buildDio(List<Interceptor> interceptors) {
    return Dio(_baseOptions())..interceptors.addAll(interceptors);
  }
}
