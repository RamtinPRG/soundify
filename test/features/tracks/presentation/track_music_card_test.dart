import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_music_card.dart';

Widget host(Widget child) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Scaffold(
    body: Directionality(
      textDirection: TextDirection.rtl,
      child: Center(child: child),
    ),
  ),
);

Finder get placeholder =>
    find.byKey(const ValueKey('track-artwork-placeholder'));

LinearGradient gradient(WidgetTester tester, Finder finder) =>
    (tester.widget<DecoratedBox>(finder).decoration as BoxDecoration).gradient!
        as LinearGradient;

void main() {
  testWidgets(
    'Album placeholder palette is stable across tracks and rebuilds',
    (tester) async {
      const first = Track(id: 'a', artist: 'Artist', album: 'Album');
      const second = Track(id: 'b', artist: 'Artist', album: 'Album');
      await tester.pumpWidget(
        host(const TrackArtwork(track: first, size: 144)),
      );
      final initial = gradient(tester, placeholder);
      expect(tester.getSize(find.byType(TrackArtwork)), const Size(144, 144));
      await tester.pumpWidget(
        host(const TrackArtwork(track: second, size: 56)),
      );
      expect(gradient(tester, placeholder), initial);
      expect(tester.getSize(find.byType(TrackArtwork)), const Size(56, 56));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tracks without albums use deterministic ID-based palettes', (
    tester,
  ) async {
    await tester.pumpWidget(host(const TrackArtwork(track: Track(id: 'a'))));
    final initial = gradient(tester, placeholder);
    await tester.pumpWidget(host(const TrackArtwork(track: Track(id: 'b'))));
    expect(gradient(tester, placeholder), isNot(initial));
    await tester.pumpWidget(host(const TrackArtwork(track: Track(id: 'a'))));
    expect(gradient(tester, placeholder), initial);
  });

  testWidgets('Small constrained artwork keeps its icon within bounds', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox.square(
          dimension: 16,
          child: TrackArtwork(track: Track(id: 'small'), size: 64),
        ),
      ),
    );
    expect(tester.getSize(placeholder), const Size(16, 16));
    expect(
      tester.getSize(find.byIcon(Icons.music_note)).width,
      lessThanOrEqualTo(16),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Music card preserves direction and delegates tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 192,
          child: TrackMusicCard(
            track: const Track(
              id: 'one',
              title: 'English title',
              artist: 'هنرمند',
            ),
            artworkSize: 176,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    final title = tester.widget<Text>(find.text('English title'));
    final artist = tester.widget<Text>(find.text('هنرمند'));
    expect(title.textDirection, TextDirection.ltr);
    expect(title.textAlign, TextAlign.right);
    expect(artist.textDirection, TextDirection.rtl);
    await tester.tap(find.text('English title'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Music card displays fallback metadata for blank strings', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 160,
          child: TrackMusicCard(
            track: const Track(id: 'empty', title: '  ', artist: ''),
            artworkSize: 144,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('بدون عنوان'), findsOneWidget);
    expect(find.text('هنرمند نامشخص'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
