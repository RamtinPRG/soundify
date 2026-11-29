import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/soundify_track_tile.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

const _track = Track(
  id: 'track-1',
  title: 'A Sky Full of Stars',
  artist: 'Coldplay',
  album: 'Ghost Stories',
  durationSeconds: 268,
);

Widget _host(
  Widget child, {
  double width = 360,
  double scale = 1,
  TextDirection direction = TextDirection.rtl,
}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('Track row uses direction-aware metadata and duration', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(SoundifyTrackTile(track: _track, showAlbum: true, onTap: () {})),
    );
    final title = tester.widget<Text>(find.text(_track.title!));
    expect(title.textDirection, TextDirection.ltr);
    expect(title.textAlign, TextAlign.right);
    expect(find.text('Coldplay • Ghost Stories'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('4:28')).textDirection,
      TextDirection.ltr,
    );
    expect(tester.getSize(find.byType(TrackArtwork)), const Size(56, 56));
    expect(
      tester.getSize(find.byType(SoundifyTrackTile)).height,
      greaterThanOrEqualTo(72),
    );
    expect(
      tester.getCenter(find.byType(TrackArtwork)).dx,
      greaterThan(tester.getCenter(find.text('4:28')).dx),
    );
    await tester.pumpWidget(
      _host(
        const SoundifyTrackTile(track: _track),
        direction: TextDirection.ltr,
      ),
    );
    expect(
      tester.widget<Text>(find.text(_track.title!)).textAlign,
      TextAlign.left,
    );
    expect(
      tester.getCenter(find.byType(TrackArtwork)).dx,
      lessThan(tester.getCenter(find.text('4:28')).dx),
    );
  });

  testWidgets('Blank metadata and invalid duration have readable fallbacks', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SoundifyTrackTile(
          track: Track(
            id: 'empty',
            title: ' ',
            artist: '',
            album: ' ',
            durationSeconds: -1,
          ),
          showAlbum: true,
        ),
      ),
    );
    expect(find.text('بدون عنوان'), findsOneWidget);
    expect(find.text('هنرمند نامشخص'), findsOneWidget);
    expect(find.text('--:--'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Contextual action is independent from the primary row tap', (
    tester,
  ) async {
    var opened = 0;
    var actions = 0;
    await tester.pumpWidget(
      _host(
        SoundifyTrackTile(
          track: _track,
          onTap: () => opened++,
          action: IconButton(
            tooltip: 'Remove track',
            onPressed: () => actions++,
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ),
      ),
    );
    await tester.tap(find.text(_track.title!));
    expect(opened, 1);
    await tester.tap(find.byTooltip('Remove track'));
    expect(actions, 1);
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Narrow enlarged-text row stacks duration and preserves action', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        SoundifyTrackTile(
          track: _track,
          showAlbum: true,
          subtitleMaxLines: 2,
          onTap: () {},
          action: IconButton(
            tooltip: 'Remove track',
            onPressed: () {},
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ),
        width: 280,
        scale: 2,
      ),
    );
    expect(
      tester.getTopLeft(find.text('4:28')).dy,
      greaterThan(tester.getTopLeft(find.text('Coldplay • Ghost Stories')).dy),
    );
    expect(
      tester.getSize(find.byType(SoundifyTrackTile)).height,
      greaterThan(72),
    );
    expect(find.byTooltip('Remove track').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selected row indicates playing or paused state', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        _host(
          const SoundifyTrackTile(
            track: _track,
            selected: true,
            isPlaying: true,
          ),
        ),
      );
      expect(find.byIcon(Icons.equalizer), findsOneWidget);
      expect(
        tester.widget<Icon>(find.byIcon(Icons.equalizer)).semanticLabel,
        'در حال پخش',
      );
      expect(find.text('4:28'), findsNothing);
      await tester.pumpWidget(
        _host(const SoundifyTrackTile(track: _track, selected: true)),
      );
      expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.equalizer), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      handle.dispose();
    }
  });
}
