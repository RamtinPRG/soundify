import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';
import 'package:soundify/features/tracks/providers/search_tracks_provider.dart';

void main() {
  test('Search provider sends correct API parameters', () async {
    RequestOptions? capturedRequest;

    final dio = Dio(
      BaseOptions(baseUrl: 'https://soundify.easyfound.ir/api/v1'),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedRequest = options;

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
                    'id': 'T-test',
                    'title': 'Test Song',
                    'artist': 'Test Artist',
                  },
                ],
              },
            ),
          );
        },
      ),
    );

    final api = ApiClient(dio: dio);

    final container = ProviderContainer(
      overrides: [
        tracksRepositoryProvider.overrideWithValue(TracksRepository(api)),
      ],
    );

    addTearDown(() {
      container.dispose();
      api.close();
    });

    final provider = searchTracksProvider((
      query: 'Coldplay',
      ordering: TrackOrdering.titleAscending,
      page: 2,
    ));
    final subscription = container.listen(provider, (_, _) {});
    try {
      final results = await container.read(provider.future);
      expect(results.results.single.title, 'Test Song');
    } finally {
      subscription.close();
    }

    expect(capturedRequest?.queryParameters['q'], 'Coldplay');
    expect(capturedRequest?.queryParameters['ordering'], 'title');
    expect(capturedRequest?.queryParameters['page'], 2);
    expect(capturedRequest?.queryParameters['page_size'], 20);
  });
}
