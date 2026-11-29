import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/auth/biometric_service.dart';
import 'package:soundify/core/auth/session_cleanup.dart';
import 'package:soundify/core/auth/session_controller.dart';
import 'package:soundify/core/storage/token_storage.dart';
import 'package:soundify/features/favorites/providers/favorites_providers.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/search/presentation/artist_search_provider.dart';
import 'package:soundify/features/tracks/data/repositories/tracks_repository.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

import '../../support/test_playback_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final automatic in [false, true]) {
    final method = automatic ? 'Automatic expiration' : 'Manual logout';
    test('$method stops playback and refreshes account caches', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final tokens = TokenStorage();
      await tokens.saveTokens(
        accessToken: 'access-a',
        refreshToken: 'refresh-a',
      );
      final session = SessionController(tokens, BiometricService());
      await session.restore();
      expect(session.status, SessionStatus.authenticated);

      final playback = TestPlaybackController(
        tracks: const [Track(id: 'a', title: 'Account A track')],
        playing: true,
      );
      var account = 'a';
      var featuredFetches = 0;
      var favoritesFetches = 0;
      var artistFetches = 0;
      PaginatedTracks dataForAccount() => PaginatedTracks(
        results: session.status == SessionStatus.authenticated
            ? [Track(id: account)]
            : const [],
      );

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(tokens),
          sessionControllerProvider.overrideWithValue(session),
          playbackControllerProvider.overrideWithValue(playback),
          featuredTracksProvider.overrideWith((ref) async {
            featuredFetches++;
            return dataForAccount();
          }),
          artistSearchTracksProvider.overrideWith((ref, args) async {
            artistFetches++;
            return dataForAccount();
          }),
          favoriteTracksProvider.overrideWith((ref, page) async {
            favoritesFetches++;
            return dataForAccount();
          }),
        ],
      );
      addTearDown(() {
        container.dispose();
        session.dispose();
        playback.dispose();
      });
      container.read(sessionCleanupProvider);
      final favoritePage = favoriteTracksProvider(1);
      final artistResults = artistSearchTracksProvider((
        query: 'song',
        artist: 'artist',
        ordering: TrackOrdering.newest,
        page: 1,
      ));
      final artistSubscription = container.listen(artistResults, (_, _) {});
      addTearDown(artistSubscription.close);
      final featuredSubscription = container.listen(
        featuredTracksProvider,
        (_, _) {},
      );
      final favoritesSubscription = container.listen(favoritePage, (_, _) {});
      addTearDown(featuredSubscription.close);
      addTearDown(favoritesSubscription.close);

      expect(
        (await container.read(featuredTracksProvider.future)).results.single.id,
        'a',
      );
      expect(
        (await container.read(favoritePage.future)).results.single.id,
        'a',
      );
      expect(
        (await container.read(artistResults.future)).results.single.id,
        'a',
      );
      expect(playback.isPlaying, isTrue);

      if (automatic) {
        // Mirror the interceptor: clear storage before notifying the controller.
        await tokens.clearTokens();
        session.sessionExpired();
      } else {
        await session.logout();
      }
      expect(session.status, SessionStatus.unauthenticated);
      expect(playback.isPlaying, isFalse);
      expect(playback.queue, isEmpty);
      expect(await tokens.getAccessToken(), isNull);
      expect(await tokens.getRefreshToken(), isNull);
      expect(
        (await container.read(featuredTracksProvider.future)).results,
        isEmpty,
      );
      expect((await container.read(favoritePage.future)).results, isEmpty);
      expect((await container.read(artistResults.future)).results, isEmpty);

      account = 'b';
      await tokens.saveTokens(
        accessToken: 'access-b',
        refreshToken: 'refresh-b',
      );
      await session.signedIn();
      expect(session.status, SessionStatus.authenticated);
      expect(
        (await container.read(featuredTracksProvider.future)).results.single.id,
        'b',
      );
      expect(
        (await container.read(favoritePage.future)).results.single.id,
        'b',
      );
      expect(
        (await container.read(artistResults.future)).results.single.id,
        'b',
      );
      expect(artistFetches, greaterThanOrEqualTo(3));
      expect(featuredFetches, greaterThanOrEqualTo(3));
      expect(favoritesFetches, greaterThanOrEqualTo(3));
      expect(playback.queue, isEmpty);
    });
  }
}
