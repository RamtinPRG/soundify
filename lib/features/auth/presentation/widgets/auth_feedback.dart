import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/typography.dart';

/// Persistent, screen-reader-announced feedback. It does not dismiss itself
/// or change the authentication state.
class AuthErrorNotice extends StatelessWidget {
  const AuthErrorNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(SoundifyShapes.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SoundifySpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.error_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              const SizedBox(width: SoundifySpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: SoundifyTypography.body.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Keep a readable label and a stable button while a request is in flight.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
    this.busyLabel = 'در حال انجام…',
    this.icon,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final String busyLabel;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(
          SoundifySizing.touchTarget,
          SoundifySizing.primaryButtonHeight,
        ),
      ),
      child: Semantics(
        liveRegion: busy,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SoundifySpacing.xs,
          runSpacing: SoundifySpacing.xxs,
          children: [
            if (busy)
              ExcludeSemantics(
                child: reducedMotion
                    ? const Icon(Icons.hourglass_empty_rounded, size: 20)
                    : SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
              )
            else if (icon case final glyph?)
              Icon(glyph),
            Text(busy ? busyLabel : label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
