import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/favorites/providers/favorites_providers.dart';
import 'package:soundify/features/library/presentation/library_screen.dart';
import 'package:soundify/features/playlists/data/models/paginated_playlists.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';

void main() {
  testWidgets('Each Library tab refreshes its own provider', (tester) async {
    var favoriteLoads = 0;
    var playlistLoads = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoriteTracksProvider.overrideWith((ref, page) async {
            favoriteLoads++;
            return const PaginatedTracks(results: []);
          }),
          playlistsProvider.overrideWith((ref, page) async {
            playlistLoads++;
            return const PaginatedPlaylists(results: []);
          }),
        ],
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> refreshVisibleTab() async {
      final indicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator).hitTestable(),
      );
      final refresh = indicator.onRefresh();
      await tester.pump();
      await refresh;
      await tester.pumpAndSettle();
    }

    var beforeFavorites = favoriteLoads;
    var beforePlaylists = playlistLoads;
    await refreshVisibleTab();
    expect(favoriteLoads, beforeFavorites + 1);
    expect(playlistLoads, beforePlaylists);

    await tester.tap(find.text('پلی‌لیست‌ها'));
    await tester.pumpAndSettle();

    beforeFavorites = favoriteLoads;
    beforePlaylists = playlistLoads;
    await refreshVisibleTab();
    expect(playlistLoads, beforePlaylists + 1);
    expect(favoriteLoads, beforeFavorites);
  });
}
