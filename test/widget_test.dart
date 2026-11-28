import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/app.dart';
import 'package:soundify/core/storage/token_storage.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';
import 'package:soundify/features/player/data/playback_controller.dart';

import 'support/test_playback_controller.dart';
import 'support/test_onboarding_store.dart';

import 'package:soundify/features/onboarding/data/onboarding_store.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage(this.accessToken);

  final String? accessToken;

  @override
  Future<String?> getAccessToken() async {
    return accessToken;
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return false;
  }
}

void main() {
  testWidgets('Shows login when no token exists', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(FakeTokenStorage(null)),
          onboardingStoreProvider.overrideWithValue(
            TestOnboardingStore(completed: true),
          ),
        ],
        child: const SoundifyApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('ورود به Soundify'), findsOneWidget);

    final context = tester.element(find.text('ورود به Soundify'));
    expect(Localizations.localeOf(context).languageCode, 'fa');
    expect(Directionality.of(context), TextDirection.rtl);
    expect(MaterialLocalizations.of(context).backButtonTooltip, isNot('Back'));
  });

  testWidgets('Restores home when a token exists', (tester) async {
    final playback = TestPlaybackController();

    addTearDown(playback.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Simulate an authenticated user
          tokenStorageProvider.overrideWithValue(
            FakeTokenStorage('test-token'),
          ),

          onboardingStoreProvider.overrideWithValue(
            TestOnboardingStore(completed: true),
          ),

          // Mock featured tracks
          featuredTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(
              results: [
                Track(
                  id: 'featured-1',
                  title: 'Featured Song',
                  artist: 'Artist A',
                ),
              ],
            ),
          ),

          // Mock recently added tracks
          latestTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(
              results: [
                Track(
                  id: 'recent-1',
                  title: 'Recent Song',
                  artist: 'Artist B',
                  durationSeconds: 245,
                ),
              ],
            ),
          ),
          playbackControllerProvider.overrideWithValue(playback),
        ],
        child: const SoundifyApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify navigation to the new Home screen
    expect(find.text('موسیقی برای هر لحظه'), findsOneWidget);

    // Verify the catalog sections
    expect(find.text('آهنگ‌های منتخب'), findsOneWidget);

    expect(find.text('Featured Song'), findsOneWidget);
  });
}
