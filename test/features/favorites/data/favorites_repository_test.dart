import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/features/favorites/data/favorites_repository.dart';

void main() {
  late Dio dio;
  late ApiClient api;
  late FavoritesRepository repository;
  late List<RequestOptions> requests;

  setUp(() {
    requests = [];

    dio = Dio(BaseOptions(baseUrl: 'https://soundify.easyfound.ir/api/v1'));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);

          if (options.method == 'GET') {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'count': 1,
                  'next': null,
                  'previous': null,
                  'results': [
                    {
                      'id': 'T-1',
                      'title': 'Test Song',
                      'artist': 'Test Artist',
                      'duration': 180,
                    },
                  ],
                },
              ),
            );
            return;
          }

          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: options.method == 'POST' ? 201 : 204,
              data: options.method == 'POST'
                  ? {'track_id': 'T-1', 'is_favorite': true}
                  : null,
            ),
          );
        },
      ),
    );

    api = ApiClient(dio: dio);
    repository = FavoritesRepository(api);
  });

  tearDown(() {
    api.close();
  });

  test('Fetches the favorites list', () async {
    final favorites = await repository.getFavorites(page: 2, pageSize: 10);

    expect(favorites.count, 1);
    expect(favorites.results.single.id, 'T-1');
    expect(favorites.results.single.title, 'Test Song');

    final request = requests.single;

    expect(request.method, 'GET');
    expect(request.uri.path, '/api/v1/favorites');
    expect(request.queryParameters['page'], 2);
    expect(request.queryParameters['page_size'], 10);
  });

  test('Adds a track to favorites', () async {
    await repository.addFavorite('T-1');

    final request = requests.single;

    expect(request.method, 'POST');
    expect(request.uri.path, '/api/v1/favorites');
    expect(request.data, {'track_id': 'T-1'});
  });

  test('Removes a track from favorites', () async {
    await repository.removeFavorite('T-1');

    final request = requests.single;

    expect(request.method, 'DELETE');
    expect(request.uri.path, '/api/v1/favorites/T-1');
  });

  test('Rejects invalid pagination', () async {
    await expectLater(repository.getFavorites(page: 0), throwsArgumentError);

    await expectLater(
      repository.getFavorites(pageSize: 51),
      throwsArgumentError,
    );

    expect(requests, isEmpty);
  });
}
