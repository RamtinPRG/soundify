import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';

import '../../../tracks/data/models/track.dart';
import 'player_artwork_hero.dart';

/// Artwork and metadata stay independent of playback controls.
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
            child: PlayerArtworkHero(
              artworkKey: const ValueKey('now-playing-artwork'),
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
    final routeAnimation = ModalRoute.of(context)?.animation;
    final progress =
        MediaQuery.disableAnimationsOf(context) || routeAnimation == null
        ? const AlwaysStoppedAnimation<double>(1)
        : routeAnimation.drive(CurveTween(curve: SoundifyMotion.curve));
    return SlideTransition(
      position: progress.drive(
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero),
      ),
      child: Column(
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
      ),
    );
  }
}
