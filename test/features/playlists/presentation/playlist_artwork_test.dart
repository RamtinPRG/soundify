import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_artwork.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_tile.dart';

void main() {
  test('Artwork palette is stable and varies by playlist ID', () {
    expect(PlaylistArtwork.paletteFor(7), PlaylistArtwork.paletteFor(7));
    expect(PlaylistArtwork.paletteFor(7), isNot(PlaylistArtwork.paletteFor(8)));
  });
  testWidgets('Playlist tile presents unknown count and private visibility', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlaylistTile(
            playlist: const Playlist(id: 1, name: 'Study', isPublic: false),
            onTap: () => opened = true,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(PlaylistArtwork)), const Size.square(64));
    expect(find.text('تعداد آهنگ نامشخص'), findsOneWidget);
    expect(find.text('خصوصی'), findsOneWidget);
    await tester.tap(find.text('Study'));
    expect(opened, isTrue);
  });
}
