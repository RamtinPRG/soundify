import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/router/soundify_player_page.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/now_playing_screen.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';
import 'package:soundify/features/player/presentation/widgets/player_artwork_hero.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

import '../../../support/test_playback_controller.dart';

const _tracks = [
  Track(id: 'first', title: 'First Song', durationSeconds: 240),
  Track(id: 'second', title: 'Second Song', durationSeconds: 180),
];
const _flightKey = ValueKey('player-artwork-flight');
const _openKey = ValueKey('mini-player-open');

GoRouter _router({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('Home')),
        bottomNavigationBar: MiniPlayer(),
      ),
    ),
    GoRoute(
      path: '/detail',
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('Detail')),
        bottomNavigationBar: MiniPlayer(),
      ),
    ),
    GoRoute(
      path: '/now-playing',
      pageBuilder: (context, state) =>
          soundifyPlayerPage(context, state, const NowPlayingScreen()),
    ),
  ],
);

Widget _host(
  GoRouter router,
  TestPlaybackController controller, {
  bool reducedMotion = false,
}) => ProviderScope(
  overrides: [playbackControllerProvider.overrideWithValue(controller)],
  child: MaterialApp.router(
    theme: ThemeData.dark(),
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
      child: child!,
    ),
  ),
);

void main() {
  testWidgets('Artwork flies to the player and returns on pop', (tester) async {
    final controller = TestPlaybackController(tracks: _tracks);
    final router = _router();
    addTearDown(controller.dispose);
    addTearDown(router.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_host(router, controller));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_openKey));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final flight = find.byKey(_flightKey);
    expect(flight, findsOneWidget);
    final flyingArtwork = find.descendant(
      of: flight,
      matching: find.byType(TrackArtwork),
    );
    expect(tester.getSize(flyingArtwork).width, greaterThan(48));
    expect(tester.getSize(flyingArtwork).width, lessThan(358));
    final radius = tester.widget<TrackArtwork>(flyingArtwork).borderRadius;
    expect(radius, greaterThan(8));
    expect(radius, lessThan(24));
    await tester.pumpAndSettle();
    expect(flight, findsNothing);
    expect(find.byType(NowPlayingScreen), findsOneWidget);
    expect(controller.currentIndex, 0);
    expect(controller.position, const Duration(seconds: 60));

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(flight, findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(_openKey), findsOneWidget);
    expect(flight, findsNothing);
    expect(controller.currentIndex, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Returning to a detail route uses the current track', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks);
    final router = _router();
    addTearDown(controller.dispose);
    addTearDown(router.dispose);
    await tester.pumpWidget(_host(router, controller));
    await tester.pumpAndSettle();
    router.push<void>('/detail');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_openKey));
    await tester.pumpAndSettle();
    await controller.next();
    await tester.pumpAndSettle();
    expect(controller.currentTrackId, 'second');
    expect(controller.currentIndex, 1);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsOneWidget);
    expect(find.text('Second Song'), findsOneWidget);
    final hero = tester.widget<Hero>(
      find.descendant(
        of: find.byType(PlayerArtworkHero),
        matching: find.byType(Hero),
      ),
    );
    expect(hero.tag, ('soundify-player-artwork', 'second'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduced motion disables shared artwork and page motion', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks);
    final router = _router();
    addTearDown(controller.dispose);
    addTearDown(router.dispose);
    await tester.pumpWidget(_host(router, controller, reducedMotion: true));
    await tester.pumpAndSettle();
    final heroMode = find.descendant(
      of: find.byType(PlayerArtworkHero),
      matching: find.byType(HeroMode),
    );
    expect(tester.widget<HeroMode>(heroMode).enabled, isFalse);
    await tester.tap(find.byKey(_openKey));
    await tester.pump();
    expect(find.byKey(_flightKey), findsNothing);
    await tester.pumpAndSettle();
    final transition = find.byType(SoundifyPlayerTransition);
    expect(transition, findsOneWidget);
    final fade = tester.widget<FadeTransition>(
      find
          .descendant(of: transition, matching: find.byType(FadeTransition))
          .first,
    );
    expect(fade.opacity.value, 1);
    expect(tester.widget<HeroMode>(heroMode).enabled, isFalse);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(_openKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Direct player navigation does not need a matching Hero', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks, playing: true);
    final router = _router(initialLocation: '/now-playing');
    addTearDown(controller.dispose);
    addTearDown(router.dispose);
    await tester.pumpWidget(_host(router, controller));
    // The playing equalizer continuously ticks; do not pumpAndSettle here.
    await tester.pump(SoundifyMotion.emphasized);
    await tester.pump();
    expect(find.byType(NowPlayingScreen), findsOneWidget);
    expect(find.byKey(_flightKey), findsNothing);
    expect(controller.isPlaying, isTrue);
    expect(controller.currentIndex, 0);
    expect(tester.takeException(), isNull);
    await controller.pause();
    await tester.pumpAndSettle();
  });
}
