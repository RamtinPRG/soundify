import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';

void main() {
  test('Readable foreground tokens meet contrast on normal dark surfaces', () {
    for (final background in [
      SoundifyColors.canvas,
      SoundifyColors.surface,
      SoundifyColors.surfaceRaised,
      SoundifyColors.surfaceOverlay,
    ]) {
      for (final foreground in [
        SoundifyColors.textPrimary,
        SoundifyColors.textSecondary,
        SoundifyColors.primary,
        SoundifyColors.error,
      ]) {
        expect(
          (foreground.computeLuminance() + 0.05) /
              (background.computeLuminance() + 0.05),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  testWidgets('Static loading feedback retains an announced label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Center(child: SoundifyBusyIndicator(label: 'Loading music')),
          ),
        ),
      );
      final indicator = find.byType(SoundifyBusyIndicator);
      final semantics = tester.widget<Semantics>(
        find.descendant(of: indicator, matching: find.byType(Semantics)).first,
      );
      expect(semantics.properties.liveRegion, isTrue);
      expect(find.bySemanticsLabel('Loading music'), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    } finally {
      handle.dispose();
    }
  });
}
