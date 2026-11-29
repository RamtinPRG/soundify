import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/shapes.dart';

/// Stable local cover: list responses contain no cover URL or track previews.
class PlaylistArtwork extends StatelessWidget {
  const PlaylistArtwork({
    super.key,
    required this.playlistId,
    required this.size,
  });

  final int playlistId;
  final double size;

  static (Color, Color) paletteFor(int id) => const [
    (SoundifyColors.featured, SoundifyColors.onFeatured),
    (SoundifyColors.latest, SoundifyColors.onLatest),
    (SoundifyColors.shortest, SoundifyColors.onShortest),
    (SoundifyColors.longest, SoundifyColors.onLongest),
    (SoundifyColors.allTracks, SoundifyColors.onAllTracks),
  ][id % 5];

  @override
  Widget build(BuildContext context) {
    final (surface, accent) = paletteFor(playlistId);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SoundifyShapes.md),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [surface, SoundifyColors.canvas],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.18)),
          ),
          child: Center(
            child: Icon(
              Icons.library_music_rounded,
              color: accent,
              size: size * 0.48,
            ),
          ),
        ),
      ),
    );
  }
}
