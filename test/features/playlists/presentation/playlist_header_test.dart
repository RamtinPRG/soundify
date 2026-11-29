import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/data/models/playlist_detail.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_header.dart';

void main() {
  testWidgets('Playlist header adapts at enlarged text size', (tester) async {
    await tester.binding.setSurfaceSize(const Size(280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const Scaffold(
            body: PlaylistHeader(
              detail: PlaylistDetail(
                playlist: Playlist(
                  id: 1,
                  name: 'Study Music',
                  description: 'A playlist for studying',
                  isPublic: true,
                  trackCount: 20,
                ),
                tracks: [],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Study Music'), findsOneWidget);
    expect(find.text('۲۰ آهنگ'), findsOneWidget);
    expect(find.text('عمومی'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
