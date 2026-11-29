import 'package:material_ui/material_ui.dart';

/// Replace indefinite motion with a static cue when accessibility preferences
/// request it, or when the surrounding branch has disabled its tickers.
class SoundifyBusyIndicator extends StatelessWidget {
  const SoundifyBusyIndicator({
    super.key,
    this.size = 24,
    this.label = 'در حال انجام',
  });

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final useStatic =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    return Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: useStatic
              ? Icon(Icons.hourglass_empty_rounded, size: size)
              : const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
