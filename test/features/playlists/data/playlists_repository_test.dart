import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/features/playlists/data/repositories/playlists_repository.dart';

void main() {
  late ApiClient api;
  late PlaylistsRepository repository;
  late List<RequestOptions> requests;

  final playlistJson = <String, dynamic>{
    'id': 7,
    'name': 'Study Music',
    'description': 'Focus playlist',
    'is_public': false,
    'track_count': 1,
    'created_at': '2026-11-20T12:00:00Z',
  };

  final detailJson = <String, dynamic>{
    ...playlistJson,
    'tracks': [
      {
        'id': 'T-1',
        'title': 'Test Song',
        'artist': 'Test Artist',
        'duration': 180,
        'position': 0,
      },
    ],
  };

  setUp(() {
    requests = [];

    final dio = Dio(
      BaseOptions(baseUrl: 'https://soundify.easyfound.ir/api/v1'),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);

          final path = options.uri.path;
          final method = options.method;

          dynamic data;
          var statusCode = 200;

          if (method == 'GET' && path.endsWith('/playlists')) {
            data = {
              'count': 1,
              'next': null,
              'previous': null,
              'results': [playlistJson],
            };
          } else if (method == 'GET' && path.endsWith('/playlists/7')) {
            data = detailJson;
          } else if (method == 'POST' && path.endsWith('/playlists')) {
            statusCode = 201;
            data = playlistJson;
          } else if (method == 'PATCH') {
            data = {
              ...playlistJson,
              ...Map<String, dynamic>.from(options.data as Map),
            };
          } else if (method == 'POST' && path.endsWith('/playlists/7/tracks')) {
            statusCode = 201;
            data = {'playlist_id': 7, 'track_id': 'T-1', 'position': 1};
          } else if (method == 'DELETE') {
            statusCode = 204;
            data = null;
          } else {
            handler.reject(
              DioException(
                requestOptions: options,
                message: 'Unexpected test request',
              ),
            );
            return;
          }

          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: statusCode,
              data: data,
            ),
          );
        },
      ),
    );

    api = ApiClient(dio: dio);
    repository = PlaylistsRepository(api);
  });

  tearDown(() {
    api.close();
  });

  test('Fetches and parses playlists', () async {
    final page = await repository.getPlaylists(page: 2, pageSize: 10);

    expect(page.count, 1);
    expect(page.results.single.id, 7);
    expect(page.results.single.name, 'Study Music');

    expect(requests.single.uri.path, '/api/v1/playlists');
    expect(requests.single.queryParameters['page'], 2);
    expect(requests.single.queryParameters['page_size'], 10);
  });

  test('Fetches details with ordered tracks', () async {
    final detail = await repository.getPlaylist(7);

    expect(detail.playlist.id, 7);
    expect(detail.tracks.length, 1);
    expect(detail.tracks.single.position, 0);
    expect(detail.tracks.single.track.id, 'T-1');
    expect(requests.single.uri.path, '/api/v1/playlists/7');
  });

  test('Creates and updates a playlist', () async {
    final created = await repository.createPlaylist(
      name: 'Study Music',
      isPublic: false,
    );

    expect(created.id, 7);
    expect(requests[0].method, 'POST');
    expect(requests[0].data['name'], 'Study Music');

    final updated = await repository.updatePlaylist(
      7,
      name: 'Focus Music',
      isPublic: true,
    );

    expect(updated.name, 'Focus Music');
    expect(updated.isPublic, true);
    expect(requests[1].method, 'PATCH');
    expect(requests[1].data['name'], 'Focus Music');
    expect(requests[1].data['is_public'], true);
  });

  test('Adds and removes playlist tracks', () async {
    await repository.addTrack(7, 'T-1');

    expect(requests[0].method, 'POST');
    expect(requests[0].uri.path, '/api/v1/playlists/7/tracks');
    expect(requests[0].data, {'track_id': 'T-1'});

    await repository.removeTrack(7, 'T-1');

    expect(requests[1].method, 'DELETE');
    expect(requests[1].uri.path, '/api/v1/playlists/7/tracks/T-1');
  });

  test('Deletes a playlist', () async {
    await repository.deletePlaylist(7);

    expect(requests.single.method, 'DELETE');
    expect(requests.single.uri.path, '/api/v1/playlists/7');
  });

  test('Rejects invalid arguments', () async {
    await expectLater(repository.getPlaylists(page: 0), throwsArgumentError);

    await expectLater(
      repository.getPlaylists(pageSize: 51),
      throwsArgumentError,
    );

    await expectLater(
      repository.createPlaylist(name: '  '),
      throwsArgumentError,
    );

    await expectLater(repository.getPlaylist(0), throwsArgumentError);

    await expectLater(repository.addTrack(7, ''), throwsArgumentError);

    expect(requests, isEmpty);
  });
}
