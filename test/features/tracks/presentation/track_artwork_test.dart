import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

void main() {
  testWidgets('Insecure or missing artwork uses the placeholder', (
    tester,
  ) async {
    for (final url in <String?>[
      null,
      '',
      'http://example.com/cover.png',
      'https:///cover.png',
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TrackArtwork(
              track: Track(id: 'T-1', coverUrl: url),
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.music_note), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    }
  });
}
