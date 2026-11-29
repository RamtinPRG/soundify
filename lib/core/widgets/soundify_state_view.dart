import 'package:material_ui/material_ui.dart';

import '../design_system/shapes.dart';
import '../design_system/spacing.dart';
import '../design_system/typography.dart';

/// Inline content: safe inside a scroll view or a centered screen body.
/// The caller controls placement and scrolling; no fixed height is imposed.
class SoundifyEmptyState extends StatelessWidget {
  const SoundifyEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.music_note_outlined,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final String title;
  final String? description;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _StateContent(
    title: title,
    description: description,
    icon: icon,
    iconColor: Theme.of(context).colorScheme.primary,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

class SoundifyErrorState extends StatelessWidget {
  const SoundifyErrorState({
    super.key,
    this.title = 'دریافت اطلاعات انجام نشد',
    this.description,
    this.onRetry,
  });

  final String title;
  final String? description;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _StateContent(
    title: title,
    description: description,
    icon: Icons.cloud_off_rounded,
    iconColor: Theme.of(context).colorScheme.error,
    actionLabel: onRetry == null ? null : 'تلاش مجدد',
    onAction: onRetry,
  );
}

class _StateContent extends StatelessWidget {
  const _StateContent({
    required this.title,
    required this.description,
    required this.icon,
    required this.iconColor,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String? description;
  final IconData icon;
  final Color iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(SoundifySpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(SoundifyShapes.lg),
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
          ),
          const SizedBox(height: SoundifySpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SoundifyTypography.titleLarge,
          ),
          if (description != null) ...[
            const SizedBox(height: SoundifySpacing.xs),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: SoundifyTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: SoundifySpacing.md),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
