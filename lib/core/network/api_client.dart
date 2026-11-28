import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_exception.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://soundify.easyfound.ir/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
      headers: {'Accept': 'application/json'},
    ),
  );

  // Debug-only metadata. Never log URLs, headers, bodies, or raw errors.
  if (kDebugMode) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          debugPrint(
            'HTTP ${response.requestOptions.method} ${response.statusCode}',
          );
          handler.next(response);
        },
        onError: (error, handler) {
          debugPrint(
            'HTTP ${error.requestOptions.method} '
            '${error.response?.statusCode ?? error.type.name}',
          );
          handler.next(error);
        },
      ),
    );
  }

  return dio;
}

class ApiClient {
  ApiClient({
    Dio? dio,
    TokenStorage? tokenStorage,
    void Function()? onSessionExpired,
  }) : _dio = dio ?? createDio() {
    if (tokenStorage != null) {
      _authInterceptor = AuthInterceptor(
        _dio,
        tokenStorage,
        onSessionExpired ?? () {},
      );

      _dio.interceptors.insert(0, _authInterceptor!);
    }
  }

  final Dio _dio;
  AuthInterceptor? _authInterceptor;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: queryParameters);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Response<dynamic>> post(String path, {Object? data}) async {
    try {
      return await _dio.post<dynamic>(path, data: data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Response<dynamic>> put(String path, {Object? data}) async {
    try {
      return await _dio.put<dynamic>(path, data: data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Response<dynamic>> delete(String path, {Object? data}) async {
    try {
      return await _dio.delete<dynamic>(path, data: data);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<Response<dynamic>> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  void close() {
    _authInterceptor?.dispose();
    _dio.close();
  }
}
