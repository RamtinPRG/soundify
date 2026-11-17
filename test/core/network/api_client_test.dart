import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/core/network/api_exception.dart';

void main() {
  test('Dio has the correct base URL', () {
    final dio = createDio();

    expect(dio.options.baseUrl, 'https://soundify.easyfound.ir/api/v1');

    dio.close();
  });

  test('HTTP 401 becomes ApiException', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 401),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ),
    );

    final api = ApiClient(dio: dio);

    await expectLater(
      api.get('/users/me'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    api.close();
  });
}
