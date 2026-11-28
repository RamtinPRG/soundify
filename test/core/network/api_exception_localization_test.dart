import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/api_exception.dart';

void main() {
  test('Connection errors use a Persian message', () {
    final error = DioException(
      requestOptions: RequestOptions(path: '/tracks'),
      type: DioExceptionType.connectionError,
    );

    expect(
      ApiException.fromDio(error).message,
      'اتصال به سرور برقرار نشد. اینترنت خود را بررسی کنید.',
    );
  });

  test('Rate limit errors retain their status and use Persian text', () {
    final request = RequestOptions(path: '/auth/otp/request');
    final error = DioException(
      requestOptions: request,
      response: Response<dynamic>(requestOptions: request, statusCode: 429),
      type: DioExceptionType.badResponse,
    );

    final result = ApiException.fromDio(error);
    expect(result.statusCode, 429);
    expect(result.message, 'تعداد درخواست‌ها زیاد است. کمی صبر کنید.');
  });
}
