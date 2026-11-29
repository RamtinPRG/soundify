import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/widgets/playback_controls.dart';
import 'package:soundify/features/player/presentation/widgets/track_play_button.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/track_details_screen.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';
import 'package:soundify/features/tracks/providers/tracks_providers.dart';

import '../../../support/test_playback_controller.dart';

const _viewed = Track(
  id: 'viewed',
  title: 'Viewed song',
  artist: 'Artist',
  album: 'Album',
  durationSeconds: 180,
  isFavorite: false,
);
const _other = Track(id: 'other', title: 'Other song');
const _playKey = ValueKey('track-detail-play');

class _PlaybackSpy extends TestPlaybackController {
  _PlaybackSpy({super.tracks, super.playing});

  Track? requested;
  List<Track>? retriedQueue;
  int? retriedIndex;
  bool sourceReady = true;

  @override
  bool get canResume => sourceReady && super.canResume;

  @override
  Future<void> play(Track track) async {
    requested = track;
  }

  @override
  Future<void> playQueue(List<Track> tracks, {int initialIndex = 0}) async {
    retriedQueue = List.of(tracks);
    retriedIndex = initialIndex;
  }
}

Widget _host(_PlaybackSpy playback, Widget screen) => ProviderScope(
  overrides: [
    playbackControllerProvider.overrideWithValue(playback),
    trackDetailsProvider.overrideWith((ref, id) async => _viewed),
  ],
  child: MaterialApp(
    theme: SoundifyTheme.dark,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: screen,
  ),
);

void main() {
  testWidgets('Details plays the viewed song, not the active song', (
    tester,
  ) async {
    final playback = _PlaybackSpy(tracks: const [_other], playing: true);
    addTearDown(playback.dispose);
    await tester.pumpWidget(
      _host(playback, const TrackDetailsScreen(id: 'viewed')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Viewed song'), findsOneWidget);
    expect(find.byKey(const ValueKey('mini-player')), findsOneWidget);
    expect(find.byType(PlaybackControls), findsNothing);
    expect(find.text('پخش این آهنگ'), findsOneWidget);
    await tester.ensureVisible(find.byKey(_playKey));
    await tester.tap(find.byKey(_playKey));
    await tester.pump();
    expect(playback.requested, same(_viewed));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Current song action pauses and resumes without replacing queue',
    (tester) async {
      final playback = _PlaybackSpy(
        tracks: const [_viewed, _other],
        playing: true,
      );
      addTearDown(playback.dispose);
      await tester.pumpWidget(
        _host(playback, const Scaffold(body: TrackPlayButton(track: _viewed))),
      );
      expect(find.text('توقف موقت این آهنگ'), findsOneWidget);
      await tester.tap(find.byKey(_playKey));
      await tester.pumpAndSettle();
      expect(playback.isPlaying, isFalse);
      expect(find.text('ادامه پخش این آهنگ'), findsOneWidget);
      await tester.tap(find.byKey(_playKey));
      await tester.pumpAndSettle();
      expect(playback.isPlaying, isTrue);
      expect(playback.queue, const [_viewed, _other]);
      expect(playback.requested, isNull);
      expect(playback.retriedQueue, isNull);
    },
  );

  testWidgets('Source retry preserves the selected queue and index', (
    tester,
  ) async {
    final playback = _PlaybackSpy(tracks: const [_other, _viewed]);
    addTearDown(playback.dispose);
    await playback.next();
    playback.sourceReady = false;
    await tester.pumpWidget(
      _host(playback, const Scaffold(body: TrackPlayButton(track: _viewed))),
    );
    expect(find.text('تلاش مجدد برای پخش'), findsOneWidget);
    await tester.tap(find.byKey(_playKey));
    await tester.pumpAndSettle();
    expect(playback.retriedQueue, const [_other, _viewed]);
    expect(playback.retriedIndex, 1);
    expect(playback.requested, isNull);
  });

  testWidgets('Artwork and identity adapt from portrait to wide layout', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final playback = _PlaybackSpy();
    addTearDown(playback.dispose);
    await tester.binding.setSurfaceSize(const Size(412, 892));
    await tester.pumpWidget(
      _host(playback, const TrackDetailsScreen(id: 'viewed')),
    );
    await tester.pumpAndSettle();
    final art = find.byType(TrackArtwork);
    final title = find.text('Viewed song');
    expect(tester.getBottomLeft(art).dy, lessThan(tester.getTopLeft(title).dy));
    expect(tester.getSize(art).width, lessThanOrEqualTo(256));
    expect(tester.takeException(), isNull);
    await tester.binding.setSurfaceSize(const Size(1000, 700));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(art).dx,
      greaterThan(tester.getTopRight(title).dx),
    );
    expect(find.byKey(const ValueKey('track-detail-actions')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
