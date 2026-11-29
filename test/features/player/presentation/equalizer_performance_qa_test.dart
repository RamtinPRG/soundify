import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/player/presentation/widgets/playback_equalizer.dart';

void main() {
  testWidgets('Equalizer reuses its painter during animation ticks', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: PlaybackEqualizer(active: true))),
    );
    final canvas = find.byKey(const ValueKey('equalizer-canvas'));
    final painter =
        tester.widget<CustomPaint>(canvas).painter! as PlaybackEqualizerPainter;
    final start = painter.clock.value;
    await tester.pump(const Duration(milliseconds: 16));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.widget<CustomPaint>(canvas).painter, same(painter));
    }
    expect(painter.clock.value, greaterThan(start));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
