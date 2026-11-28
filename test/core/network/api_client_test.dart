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

  test('PATCH errors become ApiException', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'PATCH');
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options, statusCode: 403),
              type: DioExceptionType.badResponse,
            ),
          );
        },
      ),
    );
    final api = ApiClient(dio: dio);
    addTearDown(api.close);

    await expectLater(
      api.patch('/playlists/1', data: {'name': 'Updated'}),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          403,
        ),
      ),
    );
  });

  test('PATCH forwards its body and query parameters', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'PATCH');
          expect(options.path, '/playlists/1');
          expect(options.data, {'name': 'Updated'});
          expect(options.queryParameters, {'example': 'value'});
          handler.resolve(
            Response<dynamic>(requestOptions: options, statusCode: 200),
          );
        },
      ),
    );
    final api = ApiClient(dio: dio);
    addTearDown(api.close);

    final response = await api.patch(
      '/playlists/1',
      data: {'name': 'Updated'},
      queryParameters: {'example': 'value'},
    );
    expect(response.statusCode, 200);
  });
}
