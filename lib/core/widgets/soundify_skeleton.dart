import 'package:material_ui/material_ui.dart';

import '../design_system/motion.dart';
import '../design_system/shapes.dart';
import '../design_system/spacing.dart';
import '../design_system/sizing.dart';

/// A finite color reveal preserves geometry and avoids a permanent ticker.
class SoundifySkeleton extends StatelessWidget {
  const SoundifySkeleton({
    super.key,
    required this.height,
    this.width,
    this.radius = SoundifyShapes.sm,
  }) : assert(height >= 0),
       assert(width == null || width >= 0),
       assert(radius >= 0);

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.skeletonReveal,
    );
    Widget block(Color color) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return ExcludeSemantics(
      child: duration == Duration.zero || !TickerMode.valuesOf(context).enabled
          ? block(colors.surfaceContainerHigh)
          : TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Color.lerp(
                  colors.surfaceContainerHigh,
                  colors.surface,
                  0.45,
                ),
                end: colors.surfaceContainerHigh,
              ),
              duration: duration,
              curve: SoundifyMotion.curve,
              builder: (context, color, child) => block(color!),
            ),
    );
  }
}

/// An accessible, finite list of track-row placeholders. Use within a
/// bounded-width parent; the parent owns scrolling.
class SoundifyTrackListSkeleton extends StatelessWidget {
  const SoundifyTrackListSkeleton({super.key, this.count = 4})
    : assert(count > 0);

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: 'در حال بارگذاری آهنگ‌ها',
    child: ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: SoundifySpacing.xs),
              child: Row(
                children: [
                  SoundifySkeleton(
                    width: SoundifySizing.trackArtwork,
                    height: SoundifySizing.trackArtwork,
                  ),
                  SizedBox(width: SoundifySpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FractionallySizedBox(
                          widthFactor: 0.8,
                          alignment: AlignmentDirectional.centerStart,
                          child: SoundifySkeleton(height: 16),
                        ),
                        SizedBox(height: SoundifySpacing.xs),
                        FractionallySizedBox(
                          widthFactor: 0.5,
                          alignment: AlignmentDirectional.centerStart,
                          child: SoundifySkeleton(height: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
