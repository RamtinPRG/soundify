import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/favorites/presentation/favorites_tab.dart';
import 'package:soundify/features/favorites/providers/favorites_providers.dart';
import 'package:soundify/features/tracks/data/models/paginated_tracks.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

void main() {
  testWidgets(
    'Favorites show album information and allow previous page recovery',
    (tester) async {
      int? selected;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            favoriteTracksProvider.overrideWith(
              (ref, page) async => const PaginatedTracks(
                results: [
                  Track(
                    id: 'one',
                    title: 'Song',
                    artist: 'Artist',
                    album: 'Album',
                  ),
                ],
              ),
            ),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: FavoritesTab(
                page: 2,
                onPageChanged: (page) => selected = page,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Artist • Album'), findsOneWidget);
      expect(find.text('تعداد در این صفحه: ۱'), findsOneWidget);
      await tester.tap(find.text('صفحه قبل'));
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    },
  );
}
