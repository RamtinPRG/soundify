import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/presentation/widgets/playback_equalizer.dart';

void main() {
  Future<void> render(WidgetTester tester, {required bool active}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PlaybackEqualizer(active: active)),
      ),
    );

    await tester.pump();
  }

  List<double> heights(WidgetTester tester) {
    return List.generate(
      PlaybackEqualizer.barCount,
      (index) =>
          tester.getSize(find.byKey(ValueKey('equalizer-bar-$index'))).height,
    );
  }

  testWidgets('Displays all equalizer bars', (tester) async {
    await render(tester, active: true);

    for (var index = 0; index < PlaybackEqualizer.barCount; index++) {
      expect(find.byKey(ValueKey('equalizer-bar-$index')), findsOneWidget);
    }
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
}
