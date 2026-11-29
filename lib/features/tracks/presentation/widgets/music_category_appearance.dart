import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';

import '../../data/models/music_category.dart';

/// Shared collection identity for discovery cards and catalog headers.
({Color background, Color accent, IconData icon}) musicCategoryAppearance(
  MusicCategory category,
) => switch (category) {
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
