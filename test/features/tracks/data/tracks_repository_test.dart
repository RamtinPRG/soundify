import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';

void main() {
  const trackJson = <String, dynamic>{
    'id': 'T-1',
    'title': 'Paradise',
    'artist': 'Coldplay',
    'album': 'Mylo Xyloto',
    'cover_url': 'https://example.com/cover.jpg',
    'duration': 279,
    'stream_url': 'https://example.com/audio',
    'is_favorite': false,
  };

  test('Track parses API fields correctly', () {
    final track = Track.fromJson(trackJson);

    expect(track.id, 'T-1');
    expect(track.title, 'Paradise');
    expect(track.artist, 'Coldplay');
    expect(track.durationSeconds, 279);
    expect(track.duration, const Duration(seconds: 279));
    expect(track.isFavorite, false);
  });

  test('PaginatedTracks parses results', () {
    final page = PaginatedTracks.fromJson({
      'count': 21,
      'next': 'https://example.com/tracks?page=2',
      'previous': null,
      'results': [trackJson],
    });

    expect(page.count, 21);
    expect(page.results.length, 1);
    expect(page.hasNextPage, true);
    expect(page.hasPreviousPage, false);
  });

  test('Repository sends correct requests', () async {
    final requests = <RequestOptions>[];

    final dio = Dio(
      BaseOptions(baseUrl: 'https://soundify.easyfound.ir/api/v1'),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);

          final isDetail = options.uri.path.endsWith('/tracks/T-1');

          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: isDetail
                  ? trackJson
                  : {
                      'count': 1,
                      'next': null,
                      'previous': null,
                      'results': [trackJson],
                    },
            ),
          );
        },
      ),
    );

    final api = ApiClient(dio: dio);
    addTearDown(api.close);

    final repository = TracksRepository(api);

    final tracks = await repository.getTracks(
      query: 'Paradise',
      ordering: TrackOrdering.titleAscending,
      page: 2,
      pageSize: 10,
    );

    expect(tracks.results.single.title, 'Paradise');

    final listRequest = requests[0];

    expect(listRequest.uri.path, '/api/v1/tracks');
    expect(listRequest.queryParameters['q'], 'Paradise');
    expect(listRequest.queryParameters['page'], 2);
    expect(listRequest.queryParameters['page_size'], 10);
    expect(listRequest.queryParameters['ordering'], 'title');

    final featured = await repository.getFeaturedTracks();

    expect(featured.results.length, 1);
    expect(requests[1].uri.path, '/api/v1/tracks/featured');

    final detail = await repository.getTrack('T-1');

    expect(detail.id, 'T-1');
    expect(requests[2].uri.path, '/api/v1/tracks/T-1');
  });
}
