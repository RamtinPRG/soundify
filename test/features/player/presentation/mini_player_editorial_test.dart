import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';
import 'package:soundify/features/tracks/data/models/track.dart';
import 'package:soundify/features/tracks/presentation/widgets/track_artwork.dart';

import '../../../support/test_playback_controller.dart';

const _tracks = [
  Track(
    id: 'one',
    title: 'First Song',
    artist: 'Artist A',
    durationSeconds: 240,
  ),
  Track(id: 'two', title: 'آهنگ دوم', artist: 'هنرمند', durationSeconds: 180),
];

class _StatusController extends TestPlaybackController {
  _StatusController({super.tracks = _tracks});

  bool _busy = false;
  bool _buffering = false;
  String? _error;
  Duration? _position;

  @override
  bool get isBusy => _busy;

  @override
  bool get isBuffering => _buffering;

  @override
  String? get errorMessage => _error;

  @override
  Duration get position => _position ?? super.position;

  void update({
    bool busy = false,
    bool buffering = false,
    String? error,
    Duration? position,
  }) {
    _busy = busy;
    _buffering = buffering;
    _error = error;
    _position = position;
    notifyListeners();
  }
}

Widget _host(
  PlaybackController controller, {
  TextDirection direction = TextDirection.rtl,
  bool reduced = false,
  double scale = 1,
  double bottomInset = 0,
}) => ProviderScope(
  overrides: [playbackControllerProvider.overrideWithValue(controller)],
  child: MaterialApp(
    theme: SoundifyTheme.dark,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduced,
          padding: EdgeInsets.only(bottom: bottomInset),
          viewPadding: EdgeInsets.only(bottom: bottomInset),
        ),
        child: Directionality(
          textDirection: direction,
          child: const Scaffold(
            body: SizedBox.expand(),
            bottomNavigationBar: MiniPlayer(respectBottomInset: true),
          ),
        ),
      ),
    ),
  ),
);

LinearProgressIndicator _progress(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));

void main() {
  testWidgets('RTL metadata and LTR transport keep independent direction', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks, playing: true);
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(controller));
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text('First Song'));
    expect(title.textDirection, TextDirection.ltr);
    expect(title.textAlign, TextAlign.right);
    final artwork = find.byType(TrackArtwork);
    final pause = find.widgetWithIcon(IconButton, Icons.pause_rounded);
    final next = find.widgetWithIcon(IconButton, Icons.skip_next_rounded);
    expect(tester.getSize(artwork), const Size.square(48));
    expect(
      tester.getCenter(artwork).dx,
      greaterThan(tester.getCenter(next).dx),
    );
    expect(tester.getCenter(pause).dx, lessThan(tester.getCenter(next).dx));
    expect(tester.getSize(pause).width, greaterThanOrEqualTo(48));
    expect(tester.getSize(pause).height, greaterThanOrEqualTo(48));
    expect(
      Directionality.of(tester.element(find.byType(LinearProgressIndicator))),
      TextDirection.ltr,
    );
    expect(_progress(tester).value, closeTo(0.25, 0.001));

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('آهنگ دوم')).textDirection,
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Loading feedback and error precedence preserve controls', (
    tester,
  ) async {
    final controller = _StatusController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    await tester.pumpAndSettle();

    controller.update(busy: true);
    await tester.pump();
    expect(find.text('در حال آماده‌سازی موسیقی'), findsOneWidget);
    expect(_progress(tester).value, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.skip_next_rounded),
          )
          .onPressed,
      isNull,
    );

    controller.update(buffering: true);
    await tester.pump();
    expect(find.text('در حال بارگذاری موسیقی'), findsOneWidget);
    expect(_progress(tester).value, isNull);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.play_arrow_rounded),
          )
          .onPressed,
      isNotNull,
    );

    controller.update(error: 'خطای پخش');
    await tester.pumpAndSettle();
    expect(find.text('خطای پخش'), findsOneWidget);
    expect(_progress(tester).value, closeTo(0.25, 0.001));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reduced motion uses static feedback and clamps progress', (
    tester,
  ) async {
    final controller = _StatusController();
    addTearDown(controller.dispose);
    controller.update(busy: true, position: const Duration(seconds: 300));
    await tester.pumpWidget(_host(controller, reduced: true));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(_progress(tester).value, 1.0);
    controller.update(buffering: true, position: const Duration(seconds: -5));
    await tester.pumpAndSettle();
    expect(_progress(tester).value, 0.0);
    expect(find.text('در حال بارگذاری موسیقی'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Narrow enlarged-text player retains controls and bottom inset', (
    tester,
  ) async {
    final controller = _StatusController(
      tracks: const [Track(id: 'blank', title: ' ', artist: '')],
    );
    addTearDown(controller.dispose);
    await tester.binding.setSurfaceSize(const Size(240, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_host(controller, scale: 2, bottomInset: 24));
    await tester.pumpAndSettle();
    expect(find.text('بدون عنوان'), findsOneWidget);
    expect(find.text('هنرمند نامشخص'), findsOneWidget);
    final open = find.byKey(const ValueKey('mini-player-open'));
    final play = find.widgetWithIcon(IconButton, Icons.play_arrow_rounded);
    expect(
      tester.getRect(play).top,
      greaterThanOrEqualTo(tester.getRect(open).bottom),
    );
    final bar = find.byKey(const ValueKey('mini-player'));
    expect(tester.getRect(bar).bottom, lessThanOrEqualTo(676));
    expect(_progress(tester).value, 0.0);
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isTrue);
    await controller.stop();
    await tester.pumpAndSettle();
    expect(bar, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
