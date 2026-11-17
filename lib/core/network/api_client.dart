import 'package:dio/dio.dart';

import 'api_exception.dart';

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

  // Log requests during development only.
  if (!const bool.fromEnvironment('dart.vm.product')) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        requestBody: false,
        responseBody: false,
      ),
    );
  }

  return dio;
}

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? createDio();

  final Dio _dio;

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

  void close() => _dio.close();
}
