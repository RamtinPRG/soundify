import 'package:material_ui/material_ui.dart';

import '../design_system/shapes.dart';
import '../design_system/spacing.dart';
import '../design_system/sizing.dart';

/// Static placeholder primitive. Animation is deliberately deferred to 9.2.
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
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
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
