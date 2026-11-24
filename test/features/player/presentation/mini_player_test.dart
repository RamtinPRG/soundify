import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

void main() {
  const tracks = [
    Track(
      id: 'T-1',
      title: 'First Song',
      artist: 'Artist A',
      durationSeconds: 240,
    ),
    Track(
      id: 'T-2',
      title: 'Second Song',
      artist: 'Artist B',
      durationSeconds: 180,
    ),
  ];

  testWidgets('Hides mini-player when queue is empty', (tester) async {
    final controller = TestPlaybackController();

    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: const MaterialApp(home: Scaffold(body: MiniPlayer())),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('mini-player')), findsNothing);
  });

  testWidgets('Displays current track and progress', (tester) async {
    final controller = TestPlaybackController(tracks: tracks, playing: true);

    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: const MaterialApp(home: Scaffold(body: MiniPlayer())),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('First Song'), findsOneWidget);
    expect(find.text('Artist A'), findsOneWidget);

    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );

    // 60 seconds out of 240 seconds.
    expect(indicator.value, closeTo(0.25, 0.001));
  });

  testWidgets('Supports pause resume next and stop', (tester) async {
    final controller = TestPlaybackController(tracks: tracks, playing: true);

    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: const MaterialApp(home: Scaffold(body: MiniPlayer())),
      ),
    );

    await tester.pumpAndSettle();

    // Pause.
    await tester.tap(find.byTooltip('توقف موقت'));
    await tester.pumpAndSettle();

    expect(controller.isPlaying, false);
    expect(find.byTooltip('پخش'), findsOneWidget);

    // Resume.
    await tester.tap(find.byTooltip('پخش'));
    await tester.pumpAndSettle();

    expect(controller.isPlaying, true);

    // Next track.
    await tester.tap(find.byTooltip('آهنگ بعدی'));
    await tester.pumpAndSettle();

    expect(controller.currentIndex, 1);
    expect(find.text('Second Song'), findsOneWidget);
    expect(find.text('Artist B'), findsOneWidget);

    final nextButton = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.skip_next_rounded),
    );

    expect(nextButton.onPressed, isNull);

    // Stopping clears the queue and hides the player.
    await controller.stop();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('mini-player')), findsNothing);
  });

  testWidgets('Tapping mini-player opens Now Playing', (tester) async {
    final controller = TestPlaybackController(tracks: tracks);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: MiniPlayer()),
        ),
        GoRoute(
          path: '/now-playing',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Now Playing Test Page')),
          ),
        ),
      ],
    );

    addTearDown(controller.dispose);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('mini-player-open')));

    await tester.pumpAndSettle();

    expect(find.text('Now Playing Test Page'), findsOneWidget);
  });
}
