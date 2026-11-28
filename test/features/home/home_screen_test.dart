import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/home/presentation/home_screen.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

void main() {
  testWidgets('Displays featured and recent tracks', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          featuredTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(
              results: [
                Track(
                  id: 'T-featured',
                  title: 'Featured Song',
                  artist: 'Artist A',
                ),
              ],
            ),
          ),
          latestTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(
              results: [
                Track(
                  id: 'T-recent',
                  title: 'Recent Song',
                  artist: 'Artist B',
                  durationSeconds: 245,
                ),
              ],
            ),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Featured Song'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Recent Song'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    await tester.pumpAndSettle();

    expect(find.text('Recent Song'), findsOneWidget);
    expect(find.text('4:05'), findsOneWidget);
  });

  testWidgets('Displays empty states', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          featuredTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),
          latestTracksProvider.overrideWith(
            (ref) async => const PaginatedTracks(results: []),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('هنوز آهنگ منتخبی وجود ندارد'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('هنوز آهنگی در فهرست نیست'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    await tester.pumpAndSettle();

    expect(find.text('هنوز آهنگی در فهرست نیست'), findsOneWidget);
  });
}
