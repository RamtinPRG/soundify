import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/design_system/typography.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  test('Midnight Editorial uses approved palette and typography', () {
    final theme = SoundifyTheme.dark;
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, SoundifyColors.canvas);
    expect(theme.colorScheme.primary, SoundifyColors.primary);
    expect(
      theme.colorScheme.surfaceContainerHigh,
      SoundifyColors.surfaceRaised,
    );
    expect(
      theme.textTheme.bodyMedium!.fontFamily,
      SoundifyTypography.fontFamily,
    );
    expect(theme.textTheme.bodyMedium!.fontSize, 14);
    expect(theme.textTheme.bodyMedium!.height, 1.6);
    expect(theme.textTheme.titleLarge!.fontWeight, FontWeight.w600);
    expect(
      theme.extension<SoundifySemanticColors>()!.favorite,
      SoundifyColors.favorite,
    );
    expect(
      theme.filledButtonTheme.style!.minimumSize!.resolve({})!.height,
      SoundifySizing.primaryButtonHeight,
    );
  });

  test('Text and functional outlines satisfy contrast targets', () {
    for (final surface in [
      SoundifyColors.canvas,
      SoundifyColors.surface,
      SoundifyColors.surfaceRaised,
      SoundifyColors.surfaceOverlay,
    ]) {
      expect(
        contrast(SoundifyColors.textPrimary, surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(SoundifyColors.textSecondary, surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(SoundifyColors.primary, surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(SoundifyColors.outline, surface),
        greaterThanOrEqualTo(3),
      );
    }
    expect(
      contrast(SoundifyColors.onPrimary, SoundifyColors.primary),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      contrast(
        SoundifyColors.onPrimaryContainer,
        SoundifyColors.primaryContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('Motion tokens respect reduced motion', (tester) async {
    late Duration duration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            duration = SoundifyMotion.durationOf(
              context,
              SoundifyMotion.standard,
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(duration, Duration.zero);
  });
}
