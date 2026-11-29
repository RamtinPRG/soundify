import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';

import '../../data/models/music_category.dart';

/// A presentation-only entry into a catalog collection.
/// Navigation stays with the caller, and labels can wrap at any text scale.
class MusicCategoryCard extends StatelessWidget {
  const MusicCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.horizontal = false,
  });

  final MusicCategory category;
  final VoidCallback onTap;
  final bool horizontal;

  ({Color background, Color accent, IconData icon}) get _appearance =>
      switch (category) {
        MusicCategory.featured => (
          background: SoundifyColors.featured,
          accent: SoundifyColors.onFeatured,
          icon: Icons.star_rounded,
        ),
        MusicCategory.latest => (
          background: SoundifyColors.latest,
          accent: SoundifyColors.onLatest,
          icon: Icons.auto_awesome_rounded,
        ),
        MusicCategory.shortest => (
          background: SoundifyColors.shortest,
          accent: SoundifyColors.onShortest,
          icon: Icons.timer_outlined,
        ),
        MusicCategory.longest => (
          background: SoundifyColors.longest,
          accent: SoundifyColors.onLongest,
          icon: Icons.schedule_rounded,
        ),
        MusicCategory.all => (
          background: SoundifyColors.allTracks,
          accent: SoundifyColors.onAllTracks,
          icon: Icons.library_music_rounded,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final appearance = _appearance;
    final icon = ExcludeSemantics(
      child: Container(
        width: SoundifySizing.touchTarget,
        height: SoundifySizing.touchTarget,
        decoration: BoxDecoration(
          color: appearance.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(SoundifyShapes.md),
        ),
        child: Icon(appearance.icon, color: appearance.accent, size: 28),
      ),
    );
    final label = Text(
      category.shortTitle,
      style: SoundifyTypography.title.copyWith(
        color: SoundifyColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
    final chevron = SoundifyForwardChevron(
      color: appearance.accent,
      size: SoundifySizing.smallIcon,
    );

    return Material(
      color: appearance.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SoundifyShapes.lg),
        side: BorderSide(color: appearance.accent.withValues(alpha: 0.16)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          key: ValueKey('category-${category.name}'),
          onTap: onTap,
          focusColor: appearance.accent.withValues(alpha: 0.20),
          highlightColor: appearance.accent.withValues(alpha: 0.12),
          splashColor: appearance.accent.withValues(alpha: 0.16),
          child: Padding(
            padding: const EdgeInsets.all(SoundifySpacing.sm),
            child: horizontal
                ? Row(
                    children: [
                      icon,
                      const SizedBox(width: SoundifySpacing.sm),
                      Expanded(child: label),
                      const SizedBox(width: SoundifySpacing.xs),
                      chevron,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [icon, chevron],
                      ),
                      const SizedBox(height: SoundifySpacing.sm),
                      label,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
