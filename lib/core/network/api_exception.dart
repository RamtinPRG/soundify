import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException('Connection timed out.');

      case DioExceptionType.connectionError:
        return const ApiException('Unable to connect to the server.');

      default:
        break;
    }

    switch (statusCode) {
      case 400:
        return const ApiException('Invalid request.', statusCode: 400);
      case 401:
        return const ApiException('Unauthorized.', statusCode: 401);
      case 403:
        return const ApiException('Access denied.', statusCode: 403);
      case 404:
        return const ApiException('Resource not found.', statusCode: 404);
      default:
        return ApiException(
          statusCode != null && statusCode >= 500
              ? 'Server error.'
              : 'Request failed.',
          statusCode: statusCode,
        );
    }
  }

  @override
  String toString() => message;
}
