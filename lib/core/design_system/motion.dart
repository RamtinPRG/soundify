import 'package:material_ui/material_ui.dart';

abstract final class SoundifyMotion {
  static const fast = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 200);
  static const emphasized = Duration(milliseconds: 320);
  static const atmospheric = Duration(milliseconds: 500);
  // Named roles for feedback and modal transitions; keep existing timings.
  static const overlayEnter = emphasized;
  static const overlayExit = standard;
  static const artworkReveal = standard;
  static const skeletonReveal = Duration(milliseconds: 600);
  static const feedbackDuration = Duration(seconds: 4);
  static const curve = Cubic(0.2, 0.75, 0.25, 1);

  static Duration durationOf(BuildContext context, Duration duration) =>
      (MediaQuery.maybeOf(context)?.disableAnimations ?? false)
          ? Duration.zero
          : duration;

  static AnimationStyle overlayStyleOf(BuildContext context) => AnimationStyle(
    duration: durationOf(context, overlayEnter),
    reverseDuration: durationOf(context, overlayExit),
    curve: curve,
    reverseCurve: curve,
  );
}
