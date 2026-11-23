import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/library/presentation/library_screen.dart';
import 'package:soundify/features/favorites/providers/favorites_providers.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/data/models/paginated_playlists.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';

void main() {
  testWidgets('Displays favorite tracks', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoriteTracksProvider.overrideWith(
            (ref, page) async => const PaginatedTracks(
              count: 1,
              results: [
                Track(
                  id: 'T-1',
                  title: 'Test Favorite',
                  artist: 'Test Artist',
                  durationSeconds: 245,
                ),
              ],
            ),
          ),
          playlistsProvider.overrideWith(
            (ref, page) async => const PaginatedPlaylists(results: []),
          ),
        ],
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Test Favorite'), findsOneWidget);

    expect(find.text('Test Artist'), findsOneWidget);

    expect(find.text('4:05'), findsOneWidget);
  });

  testWidgets('Switches to playlists tab', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoriteTracksProvider.overrideWith(
            (ref, page) async => const PaginatedTracks(results: []),
          ),
          playlistsProvider.overrideWith(
            (ref, page) async => const PaginatedPlaylists(
              count: 1,
              results: [
                Playlist(
                  id: 7,
                  name: 'Study Music',
                  description: 'Music for studying',
                  trackCount: 2,
                ),
              ],
            ),
          ),
        ],
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text('پلی‌لیست‌ها'));
    await tester.pumpAndSettle();

    expect(find.text('Study Music'), findsOneWidget);

    expect(find.textContaining('2 آهنگ'), findsOneWidget);
  });
}
