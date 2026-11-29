import 'package:material_ui/material_ui.dart';

import '../design_system/motion.dart';

/// Crossfade only when an asynchronous image becomes available. The caller
/// owns the dimensions, the image provider, errors and placeholder artwork.
class SoundifyArtworkReveal extends StatelessWidget {
  const SoundifyArtworkReveal({
    super.key,
    required this.ready,
    required this.synchronouslyLoaded,
    required this.image,
    required this.placeholder,
  });

  final bool ready;
  final bool synchronouslyLoaded;
  final Widget image;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.artworkReveal,
    );
    if (synchronouslyLoaded ||
        duration == Duration.zero ||
        !TickerMode.valuesOf(context).enabled) {
      return ready ? image : placeholder;
    }
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: SoundifyMotion.curve,
      child: SizedBox.expand(
        key: ValueKey(ready),
        child: ready ? image : placeholder,
      ),
    );
  }
}
