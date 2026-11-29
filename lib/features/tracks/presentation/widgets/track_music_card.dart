import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../data/models/track.dart';
import 'track_artwork.dart';

/// Artwork-led music card. The parent controls its width and height and
/// supplies the action; the card does not own navigation or playback state.
class TrackMusicCard extends StatelessWidget {
  const TrackMusicCard({
    super.key,
    required this.track,
    required this.artworkSize,
    required this.onTap,
  });

  final Track track;
  final double artworkSize;
  final VoidCallback onTap;

  String _metadata(String? value, String fallback) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? fallback : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SoundifyShapes.lg),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(SoundifySpacing.xs),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: TrackArtwork(
                    track: track,
                    size: artworkSize,
                    borderRadius: SoundifyShapes.md,
                  ),
                ),
                const SizedBox(height: SoundifySpacing.sm),
                SoundifyMetadataText(
                  _metadata(track.title, 'بدون عنوان'),
                  style: SoundifyTypography.title.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: SoundifySpacing.xxs),
                SoundifyMetadataText(
                  _metadata(track.artist, 'هنرمند نامشخص'),
                  style: SoundifyTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
