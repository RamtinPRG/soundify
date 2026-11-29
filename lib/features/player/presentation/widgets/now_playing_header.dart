import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';

import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/widgets/track_artwork.dart';

/// Artwork and metadata stay independent of playback controls. Their colors
/// are intentionally static until the artwork palette work in Step 4.3.
class NowPlayingArtwork extends StatelessWidget {
  const NowPlayingArtwork({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = SoundifyLayout.artworkSize(
          availableWidth: constraints.maxWidth,
          maximum: SoundifySizing.playerArtworkMax,
          viewportHeight: MediaQuery.sizeOf(context).height,
        );
        return Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SoundifyShapes.xl),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.32),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TrackArtwork(
              key: const ValueKey('now-playing-artwork'),
              track: track,
              size: size,
              borderRadius: SoundifyShapes.xl,
            ),
          ),
        );
      },
    );
  }
}

class NowPlayingMetadata extends StatelessWidget {
  const NowPlayingMetadata({super.key, required this.track});

  final Track track;

  String _nonEmpty(String? value, String fallback) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? fallback : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final direction = Directionality.of(context);
    final title = _nonEmpty(track.title, 'بدون عنوان');
    final artist = _nonEmpty(track.artist, 'هنرمند نامشخص');
    final album = track.album?.trim();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            key: const ValueKey('now-playing-title'),
            textDirection: metadataDirection(title, fallback: direction),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SoundifyTypography.pageTitle.copyWith(
              color: colors.onSurface,
            ),
          ),
        ),
        const SizedBox(height: SoundifySpacing.xs),
        Text(
          artist,
          textDirection: metadataDirection(artist, fallback: direction),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: SoundifyTypography.bodyLarge.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (album != null && album.isNotEmpty) ...[
          const SizedBox(height: SoundifySpacing.xxs),
          Text(
            album,
            textDirection: metadataDirection(album, fallback: direction),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: SoundifyTypography.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
