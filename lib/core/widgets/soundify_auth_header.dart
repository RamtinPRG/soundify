import 'package:material_ui/material_ui.dart';

import '../design_system/shapes.dart';
import '../design_system/spacing.dart';
import '../design_system/typography.dart';
import 'soundify_logo.dart';

/// A decorative, theme-aware illustration shared by onboarding and auth.
class SoundifyAuthIllustration extends StatelessWidget {
  const SoundifyAuthIllustration({
    super.key,
    required this.icon,
    this.size = 112,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = size.clamp(0.0, constraints.maxWidth).toDouble();
          return Center(
            child: Container(
              width: side,
              height: side,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(SoundifyShapes.xl),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colors.primaryContainer,
                    colors.surfaceContainerHigh,
                  ],
                ),
                border: Border.all(color: colors.outlineVariant),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: side * 0.48, color: colors.primary),
            ),
          );
        },
      ),
    );
  }
}

/// A centered header without fixed height or an artificial text scale.
/// With no icon, use the existing Soundify brand asset.
class SoundifyAuthHeader extends StatelessWidget {
  const SoundifyAuthHeader({
    super.key,
    required this.title,
    this.description,
    this.icon,
  });

  final String title;
  final String? description;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (icon case final glyph?)
          SoundifyAuthIllustration(icon: glyph)
        else
          const SoundifyLogo(size: 88, showName: false),
        const SizedBox(height: SoundifySpacing.lg),
        Semantics(
          header: true,
          child: Text(
            title,
            style: SoundifyTypography.pageTitle,
            textAlign: TextAlign.center,
          ),
        ),
        if (description case final message?) ...[
          const SizedBox(height: SoundifySpacing.xs),
          Text(
            message,
            style: SoundifyTypography.body.copyWith(
              color: colors.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
