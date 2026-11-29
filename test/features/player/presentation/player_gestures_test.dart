import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/now_playing_screen.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';
import 'package:soundify/features/player/presentation/widgets/player_gestures.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

const _tracks = [
  Track(id: 'one', title: 'First Song', durationSeconds: 240),
  Track(id: 'two', title: 'Second Song', durationSeconds: 180),
  Track(id: 'three', title: 'Third Song', durationSeconds: 200),
];

class _GestureController extends TestPlaybackController {
  _GestureController() : super(tracks: _tracks);

  bool _busy = false;

  @override
  bool get isBusy => _busy;

  void setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }
}

Widget _playerHost(
  PlaybackController controller, {
  TextDirection direction = TextDirection.rtl,
}) => ProviderScope(
  overrides: [playbackControllerProvider.overrideWithValue(controller)],
  child: MaterialApp(
    theme: ThemeData.dark(),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: Directionality(
          textDirection: direction,
          child: const NowPlayingScreen(),
        ),
      ),
    ),
  ),
);

void main() {
  final feedback = <Object?>[];

  setUp(() {
    feedback.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate' &&
              call.arguments == 'HapticFeedbackType.selectionClick') {
            feedback.add(call.arguments);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets('Skip feedback is emitted only for available operations', (
    tester,
  ) async {
    final controller = _GestureController();
    addTearDown(controller.dispose);
    await skipPlayerTrack(controller, forward: false);
    expect(feedback, isEmpty);
    controller.setBusy(true);
    await skipPlayerTrack(controller, forward: true);
    expect(feedback, isEmpty);
    controller.setBusy(false);
    await skipPlayerTrack(controller, forward: true);
    expect(controller.currentIndex, 1);
    expect(feedback, hasLength(1));
    await skipPlayerTrack(controller, forward: true);
    await skipPlayerTrack(controller, forward: true);
    expect(controller.currentIndex, 2);
    expect(feedback, hasLength(2));
    await controller.stop();
    await skipPlayerTrack(controller, forward: false);
    expect(feedback, hasLength(2));
  });

  testWidgets('Artwork swipes match LTR transport in both app directions', (
    tester,
  ) async {
    final controller = _GestureController();
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final artwork = find.byKey(const ValueKey('now-playing-artwork'));
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(_playerHost(controller, direction: direction));
      await tester.pumpAndSettle();
      feedback.clear();
      await tester.drag(artwork, const Offset(-30, 0));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 0);
      expect(feedback, isEmpty);
      await tester.drag(artwork, const Offset(-100, 0));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 1);
      expect(feedback, hasLength(1));
      await tester.drag(artwork, const Offset(100, 0));
      await tester.pumpAndSettle();
      expect(controller.currentIndex, 0);
      expect(feedback, hasLength(2));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Track changes and busy state invalidate artwork drags', (
    tester,
  ) async {
    final controller = _GestureController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_playerHost(controller));
    await tester.pumpAndSettle();
    final artwork = find.byKey(const ValueKey('now-playing-artwork'));
    final gesture = await tester.startGesture(tester.getCenter(artwork));
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump();
    await controller.next();
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 1);
    expect(feedback, isEmpty);

    controller.setBusy(true);
    await tester.pump();
    await tester.drag(artwork, const Offset(-100, 0));
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 1);
    expect(feedback, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mini-player upward swipe opens once and retains tap access', (
    tester,
  ) async {
    final controller = _GestureController();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(
            body: SizedBox.expand(),
            bottomNavigationBar: MiniPlayer(),
          ),
        ),
        GoRoute(
          path: '/now-playing',
          builder: (context, state) => const Scaffold(body: Text('Player')),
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
    final metadata = find.byKey(const ValueKey('mini-player-open'));
    await tester.drag(metadata, const Offset(0, -30));
    await tester.pumpAndSettle();
    expect(find.text('Player'), findsNothing);
    expect(feedback, isEmpty);
    await tester.drag(metadata, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(find.text('Player'), findsOneWidget);
    expect(feedback, hasLength(1));
    router.pop();
    await tester.pumpAndSettle();
    expect(router.canPop(), isFalse);
    expect(metadata, findsOneWidget);
    await tester.tap(metadata);
    await tester.pumpAndSettle();
    expect(find.text('Player'), findsOneWidget);
    expect(controller.currentIndex, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Transport buttons share guarded selection feedback', (
    tester,
  ) async {
    final controller = _GestureController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_playerHost(controller));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const ValueKey('transport-toggle'));
    final next = find.byKey(const ValueKey('transport-next'));
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    feedback.clear();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isTrue);
    expect(feedback, hasLength(1));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isFalse);
    expect(feedback, hasLength(2));
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 1);
    expect(feedback, hasLength(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Vertical artwork scrolling leaves playback unchanged', (
    tester,
  ) async {
    final controller = _GestureController();
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_playerHost(controller));
    await tester.pumpAndSettle();
    final scroll = tester.widget<CustomScrollView>(
      find.byKey(const PageStorageKey('now-playing-scroll')),
    );
    await tester.drag(
      find.byKey(const ValueKey('now-playing-artwork')),
      const Offset(0, -140),
    );
    await tester.pumpAndSettle();
    expect(scroll.controller!.offset, greaterThan(0));
    expect(controller.currentIndex, 0);
    expect(feedback, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
