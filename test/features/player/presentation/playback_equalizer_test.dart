import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/presentation/widgets/playback_equalizer.dart';

void main() {
  Future<void> render(
    WidgetTester tester, {
    required bool active,
    bool reducedMotion = false,
    bool tickerEnabled = true,
    double width = 260,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(disableAnimations: reducedMotion),
              child: TickerMode(
                enabled: tickerEnabled,
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: PlaybackEqualizer(active: active),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final canvas = find.byKey(const ValueKey('equalizer-canvas'));

  PlaybackEqualizerPainter painter(WidgetTester tester) =>
      tester.widget<CustomPaint>(canvas).painter! as PlaybackEqualizerPainter;

  List<double> heights(WidgetTester tester) =>
      List.generate(PlaybackEqualizer.barCount, painter(tester).barHeight);

  testWidgets('Displays all equalizer bars in one paint layer', (tester) async {
    await render(tester, active: true);
    expect(canvas, findsOneWidget);
    expect(heights(tester), hasLength(PlaybackEqualizer.barCount));
    expect(tester.getSize(canvas), const Size(260, 56));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bar heights change over time', (tester) async {
    await render(tester, active: true);

    final firstHeights = heights(tester);

    await tester.pump(const Duration(milliseconds: 100));

    final secondHeights = heights(tester);

    expect(secondHeights, isNot(equals(firstHeights)));
  });

  testWidgets('Pausing stops animation', (tester) async {
    await render(tester, active: true);

    await tester.pump(const Duration(milliseconds: 100));

    await render(tester, active: false);

    final pausedHeights = heights(tester);

    expect(
      pausedHeights,
      everyElement(closeTo(PlaybackEqualizer.minBarHeight, 0.01)),
    );

    await tester.pump(const Duration(seconds: 1));

    expect(heights(tester), equals(pausedHeights));
  });

  testWidgets('Bar heights remain within bounds', (tester) async {
    await render(tester, active: true);

    for (var frame = 0; frame < 30; frame++) {
      await tester.pump(const Duration(milliseconds: 16));

      expect(
        heights(tester),
        everyElement(
          inInclusiveRange(
            PlaybackEqualizer.minBarHeight,
            PlaybackEqualizer.maxBarHeight,
          ),
        ),
      );
    }
  });

  testWidgets('Reduced motion freezes the active waveform and resumes', (
    tester,
  ) async {
    await render(tester, active: true, reducedMotion: true);
    final first = heights(tester);
    expect(first.any((h) => h > PlaybackEqualizer.minBarHeight), isTrue);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(heights(tester), first);
    await render(tester, active: true);
    await tester.pump(const Duration(milliseconds: 150));
    expect(heights(tester), isNot(equals(first)));
  });

  testWidgets('Disabled ticker stops animation and can resume', (tester) async {
    await render(tester, active: true);
    await tester.pump(const Duration(milliseconds: 150));
    await render(tester, active: true, tickerEnabled: false);
    final stopped = heights(tester);
    expect(stopped, everyElement(PlaybackEqualizer.minBarHeight));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(heights(tester), stopped);
    await render(tester, active: true);
    await tester.pump(const Duration(milliseconds: 150));
    expect(heights(tester), isNot(equals(stopped)));
  });

  testWidgets('Narrow canvas paints without overflow or remounting', (
    tester,
  ) async {
    await render(tester, active: true, width: 96);
    final element = tester.element(canvas);
    expect(tester.getSize(canvas), const Size(96, 56));
    final first = heights(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.element(canvas), same(element));
    expect(heights(tester), isNot(equals(first)));
    expect(tester.takeException(), isNull);
  });

  test('Integer harmonics join seamlessly at the loop boundary', () {
    PlaybackEqualizerPainter at(double phase) => PlaybackEqualizerPainter(
      clock: AlwaysStoppedAnimation<double>(phase),
      active: true,
      reducedMotion: false,
      color: Colors.white,
    );
    final start = at(0);
    final end = at(1);
    for (var index = 0; index < PlaybackEqualizer.barCount; index++) {
      expect(end.barHeight(index), closeTo(start.barHeight(index), 1e-8));
    }
  });
}
