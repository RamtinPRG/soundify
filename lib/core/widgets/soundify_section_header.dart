import 'package:material_ui/material_ui.dart';

import '../design_system/spacing.dart';
import '../design_system/typography.dart';

/// A direction-aware heading. The action can wrap onto its own line rather
/// than squeezing the title on narrow screens or at large text scales.
class SoundifySectionHeader extends StatelessWidget {
  const SoundifySectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: SoundifySpacing.sm,
      runSpacing: SoundifySpacing.xs,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: SoundifyTypography.sectionTitle),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: SoundifySpacing.xxs),
              Text(
                subtitle!,
                style: SoundifyTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}
