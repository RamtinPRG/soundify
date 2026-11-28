import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/category_tracks_screen.dart';
import 'package:soundify/features/tracks/providers/category_tracks_provider.dart';

import '../../../support/test_playback_controller.dart';

void main() {
  testWidgets('Displays category tracks and supports pagination', (
    tester,
  ) async {
    final playback = TestPlaybackController();

    addTearDown(playback.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playbackControllerProvider.overrideWithValue(playback),

          categoryTracksProvider.overrideWith((ref, request) async {
            expect(request.category, MusicCategory.shortest);

            return PaginatedTracks(
              count: 2,

              next: request.page == 1 ? 'https://example.com?page=2' : null,

              results: [
                Track(
                  id: 'T-${request.page}',
                  title: 'Song ${request.page}',
                  artist: 'Test Artist',
                  durationSeconds: 120,
                ),
              ],
            );
          }),
        ],

        child: const MaterialApp(
          home: CategoryTracksScreen(category: MusicCategory.shortest),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('آهنگ‌های کوتاه‌تر'), findsOneWidget);

    expect(find.text('Song 1'), findsOneWidget);

    expect(find.text('2:00'), findsOneWidget);

    // Navigate to the second page.
    await tester.tap(find.text('صفحه بعد'));
    await tester.pumpAndSettle();

    expect(find.text('Song 2'), findsOneWidget);

    expect(find.text('Song 1'), findsNothing);

    // The last page must disable Next.
    final nextButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'صفحه بعد'),
    );

    expect(nextButton.onPressed, isNull);

    // Return to the previous page.
    await tester.tap(find.text('صفحه قبل'));
    await tester.pumpAndSettle();

    expect(find.text('Song 1'), findsOneWidget);
  });

  testWidgets('Displays empty category state', (tester) async {
    final playback = TestPlaybackController();

    addTearDown(playback.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playbackControllerProvider.overrideWithValue(playback),

          categoryTracksProvider.overrideWith(
            (ref, request) async =>
                const PaginatedTracks(results: [], count: 0),
          ),
        ],

        child: const MaterialApp(
          home: CategoryTracksScreen(category: MusicCategory.featured),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('آهنگی یافت نشد'), findsOneWidget);
  });
}
