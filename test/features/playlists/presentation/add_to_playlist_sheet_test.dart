import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/data/models/paginated_playlists.dart';
import 'package:soundify/features/playlists/providers/playlists_providers.dart';
import 'package:soundify/features/playlists/presentation/widgets/add_to_playlist_sheet.dart';

void main() {
  testWidgets('Opens playlist picker and displays playlists', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistsProvider.overrideWith(
            (ref, page) async => const PaginatedPlaylists(
              count: 1,
              results: [
                Playlist(
                  id: 7,
                  name: 'Study Music',
                  trackCount: 3,
                  isPublic: false,
                ),
              ],
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Center(child: AddToPlaylistButton(trackId: 'T-1')),
          ),
        ),
      ),
    );

    await tester.tap(find.text('افزودن به پلی‌لیست'));

    await tester.pumpAndSettle();

    expect(find.text('انتخاب پلی‌لیست'), findsOneWidget);

    expect(find.text('Study Music'), findsOneWidget);

    expect(find.text('3 آهنگ'), findsOneWidget);

    expect(find.text('صفحه 1'), findsOneWidget);
  });
}
