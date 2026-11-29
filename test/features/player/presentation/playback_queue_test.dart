import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/now_playing_screen.dart';
import 'package:soundify/features/player/presentation/widgets/playback_queue.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/soundify_track_tile.dart';

import '../../../support/test_playback_controller.dart';

class _QueueController extends TestPlaybackController {
  _QueueController({required super.tracks});

  bool _busy = false;
  final jumps = <int>[];

  @override
  bool get isBusy => _busy;

  void setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }

  @override
  Future<void> jumpTo(int index) async {
    jumps.add(index);
    while (currentIndex! < index) {
      await next();
    }
    while (currentIndex! > index) {
      await previous();
    }
  }
}

List<Track> _tracks(int count) => List.generate(
  count,
  (index) => Track(
    id: 'track-$index',
    title: 'Track $index',
    artist: 'Artist',
    durationSeconds: 180,
  ),
);

Finder _row(int index) => find.byKey(ValueKey('queue-item-$index'));

Widget _queueHost(
  _QueueController controller,
  GlobalKey headerKey, {
  double scale = 1,
}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: ListenableBuilder(
            listenable: controller,
            builder: (context, child) => CustomScrollView(
              slivers: [
                PlaybackQueue(
                  controller: controller,
                  headerKey: headerKey,
                  onShowPlayer: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('Queue groups history, current track and upcoming tracks', (
    tester,
  ) async {
    final controller = _QueueController(tracks: _tracks(4));
    addTearDown(controller.dispose);
    await controller.next();
    await tester.pumpWidget(_queueHost(controller, GlobalKey()));
    await tester.pumpAndSettle();

    expect(find.text('۲ از ۴'), findsOneWidget);
    expect(find.text('آهنگ فعلی'), findsOneWidget);
    expect(find.text('در ادامه · ۲'), findsOneWidget);
    expect(_row(0), findsNothing);
    expect(tester.widget<SoundifyTrackTile>(_row(1)).selected, isTrue);
    expect(tester.widget<SoundifyTrackTile>(_row(2)).selected, isFalse);

    final toggle = find.byKey(const ValueKey('queue-history-toggle'));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_row(0), findsOneWidget);
    expect(tester.getRect(_row(0)).top, lessThan(tester.getRect(_row(1)).top));
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_row(0), findsNothing);
    expect(controller.queue.map((track) => track.id), [
      'track-0',
      'track-1',
      'track-2',
      'track-3',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Queue selection uses original indices and respects busy state', (
    tester,
  ) async {
    final controller = _QueueController(tracks: _tracks(3));
    addTearDown(controller.dispose);
    await tester.pumpWidget(_queueHost(controller, GlobalKey()));
    await tester.pumpAndSettle();

    controller.setBusy(true);
    await tester.pump();
    expect(tester.widget<SoundifyTrackTile>(_row(2)).onTap, isNull);
    expect(controller.jumps, isEmpty);
    controller.setBusy(false);
    await tester.pumpAndSettle();
    await tester.ensureVisible(_row(2));
    await tester.tap(_row(2));
    await tester.pumpAndSettle();
    expect(controller.jumps, [2]);
    expect(controller.currentIndex, 2);
    expect(tester.widget<SoundifyTrackTile>(_row(2)).selected, isTrue);
    expect(find.text('۳ از ۳'), findsOneWidget);
    expect(find.text('آهنگ دیگری در صف پخش نیست'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Long upcoming lists remain lazy with enlarged RTL text', (
    tester,
  ) async {
    final controller = _QueueController(tracks: _tracks(100));
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 650);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_queueHost(controller, GlobalKey(), scale: 2));
    await tester.pumpAndSettle();
    expect(_row(99), findsNothing);
    expect(find.byType(SoundifyTrackTile).evaluate().length, lessThan(100));
    await tester.scrollUntilVisible(_row(8), 250);
    expect(_row(8), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Player shortcut scrolls to queue and back without seeking', (
    tester,
  ) async {
    final controller = _QueueController(tracks: _tracks(30));
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const NowPlayingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scroll = tester
        .widget<CustomScrollView>(
          find.byKey(const PageStorageKey('now-playing-scroll')),
        )
        .controller!;
    expect(scroll.offset, 0);
    await tester.tap(find.byTooltip('رفتن به صف پخش'));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(0));
    final back = find.text('بازگشت به پخش');
    expect(back.hitTestable(), findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(controller.currentIndex, 0);
    expect(controller.position, const Duration(seconds: 60));
    expect(controller.jumps, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
