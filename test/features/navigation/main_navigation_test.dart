import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/app.dart';
import 'package:soundify/core/router/widgets/soundify_bottom_navigation.dart';
import 'package:soundify/core/storage/token_storage.dart';

import 'package:soundify/features/favorites/providers/favorites_providers.dart';
import 'package:soundify/features/playlists/data/models/paginated_playlists.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';

import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/onboarding/data/onboarding_store.dart';

import '../../support/test_playback_controller.dart';
import '../../support/test_onboarding_store.dart';

class FakeTokenStorage extends TokenStorage {
  @override
  Future<String?> getAccessToken() async => 'test-token';

  @override
  Future<bool> isBiometricEnabled() async => false;
}

void main() {
  testWidgets('Switches between Home and Library tabs', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final playback = TestPlaybackController();

    addTearDown(playback.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Simulate an authenticated user.
          tokenStorageProvider.overrideWithValue(FakeTokenStorage()),

          // Mock Home data.
          latestTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),

          featuredTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),

          // Mock Library favorites.
          favoriteTracksProvider.overrideWith(
            (ref, page) async => const PaginatedTracks(results: []),
          ),

          // Mock Library playlists.
          playlistsProvider.overrideWith(
            (ref, page) async => const PaginatedPlaylists(results: []),
          ),
          playbackControllerProvider.overrideWithValue(playback),
          onboardingStoreProvider.overrideWithValue(
            TestOnboardingStore(completed: true),
          ),
        ],
        child: const SoundifyApp(),
      ),
    );

    await tester.pumpAndSettle();

    final navBar = find.byType(SoundifyBottomNavigation);

    // Home is initially selected.
    expect(navBar, findsOneWidget);

    expect(tester.widget<SoundifyBottomNavigation>(navBar).selectedIndex, 0);

    expect(find.text('موسیقی برای هر لحظه'), findsOneWidget);

    // Switch to Library.
    await tester.tap(find.byKey(const ValueKey('soundify-nav-library')));
    await tester.pumpAndSettle();

    expect(tester.widget<SoundifyBottomNavigation>(navBar).selectedIndex, 2);

    // Verify the new Library screen.
    expect(find.text('آهنگ‌های موردعلاقه'), findsOneWidget);

    expect(
      find.text('هنوز آهنگی را به علاقه‌مندی‌ها اضافه نکرده‌اید'),
      findsOneWidget,
    );

    // Return to Home.
    await tester.tap(find.byKey(const ValueKey('soundify-nav-home')));
    await tester.pumpAndSettle();

    expect(tester.widget<SoundifyBottomNavigation>(navBar).selectedIndex, 0);

    expect(find.text('موسیقی برای هر لحظه'), findsOneWidget);

    // Change the available width while the real router is mounted.
    await tester.binding.setSurfaceSize(const Size(1000, 800));
    await tester.pumpAndSettle();
    final rail = find.byType(SoundifyNavigationRail);
    expect(navBar, findsNothing);
    expect(tester.widget<SoundifyNavigationRail>(rail).selectedIndex, 0);
    expect(find.text('موسیقی برای هر لحظه'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('soundify-nav-library')));
    await tester.pumpAndSettle();
    expect(tester.widget<SoundifyNavigationRail>(rail).selectedIndex, 2);
    expect(find.text('آهنگ‌های موردعلاقه'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(430, 1000));
    await tester.pumpAndSettle();
    expect(rail, findsNothing);
    expect(tester.widget<SoundifyBottomNavigation>(navBar).selectedIndex, 2);
    expect(find.text('آهنگ‌های موردعلاقه'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
