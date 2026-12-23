import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_exception.dart';

/// Retrofit + OkHttp in one place: base URL, timeouts, logging, error mapping.
class ApiClient {
  ApiClient({required String baseUrl, HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(responseBody: true));
    }
  }

  final Dio _dio;

  Future<Object?> get(String path) => _send(() => _dio.get<Object?>(path));

  Future<Object?> post(String path, Object body) =>
      _send(() => _dio.post<Object?>(path, data: body));

  Future<Object?> put(String path, Object body) =>
      _send(() => _dio.put<Object?>(path, data: body));

  Future<void> delete(String path) => _send(() => _dio.delete<Object?>(path));

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError => const NetworkException(),
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const TimeoutApiException(),
        _ => ServerException(e.response?.statusCode),
      };
    }
  }
}
