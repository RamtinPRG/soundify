import 'package:material_ui/material_ui.dart';

import '../design_system/colors.dart';
import '../design_system/motion.dart';
import '../design_system/spacing.dart';

/// Uses the existing ScaffoldMessenger and theme rather than a custom overlay.
/// The message remains the accessible content; its icon is decorative.
void showSoundifyMessage(
  BuildContext context,
  String message, {
  bool error = false,
}) {
  final colors = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      duration: SoundifyMotion.feedbackDuration,
      content: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              error ? Icons.error_outline : Icons.check_circle_outline,
              color: error ? colors.error : SoundifyColors.success,
              size: 20,
            ),
          ),
          const SizedBox(width: SoundifySpacing.sm),
          Expanded(child: Text(message)),
        ],
      ),
    ),
    snackBarAnimationStyle: AnimationStyle(
      duration: SoundifyMotion.durationOf(context, SoundifyMotion.standard),
      reverseDuration: SoundifyMotion.durationOf(context, SoundifyMotion.fast),
    ),
  );
}
