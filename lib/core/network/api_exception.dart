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
        return const ApiException(
          'زمان اتصال به سرور به پایان رسید. دوباره تلاش کنید.',
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          'اتصال به سرور برقرار نشد. اینترنت خود را بررسی کنید.',
        );

      case DioExceptionType.cancel:
        return const ApiException('درخواست لغو شد.');

      default:
        break;
    }

    switch (statusCode) {
      case 400:
        return const ApiException(
          'اطلاعات درخواست نامعتبر است.',
          statusCode: 400,
        );
      case 401:
        return const ApiException(
          'ورود به حساب کاربری لازم است.',
          statusCode: 401,
        );
      case 403:
        return const ApiException(
          'دسترسی به این بخش امکان‌پذیر نیست.',
          statusCode: 403,
        );
      case 404:
        return const ApiException('مورد درخواستی پیدا نشد.', statusCode: 404);
      case 409:
        return const ApiException(
          'اطلاعات با داده‌های موجود تداخل دارد.',
          statusCode: 409,
        );
      case 429:
        return const ApiException(
          'تعداد درخواست‌ها زیاد است. کمی صبر کنید.',
          statusCode: 429,
        );
      default:
        return ApiException(
          statusCode != null && statusCode >= 500
              ? 'خطایی در سرور رخ داد. دوباره تلاش کنید.'
              : 'درخواست انجام نشد. دوباره تلاش کنید.',
          statusCode: statusCode,
        );
    }
  }

  @override
  String toString() => message;
}
