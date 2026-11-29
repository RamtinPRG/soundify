import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/widgets/soundify_artwork_reveal.dart';

import '../../data/models/track.dart';

/// Bucket small artwork decode widths in physical pixels. A null hint leaves
/// large artwork at original resolution, preserving the player/palette cache.
int? artworkThumbnailCacheWidth(double size, double devicePixelRatio) {
  if (!size.isFinite ||
      !devicePixelRatio.isFinite ||
      size <= 0 ||
      size > 144 ||
      devicePixelRatio <= 0) {
    return null;
  }
  final pixels = size * devicePixelRatio;
  for (final bucket in [64, 128, 256, 512, 1024]) {
    if (pixels <= bucket) return bucket;
  }
  return 1024;
}

/// Square decorative artwork. The surrounding music metadata supplies the
/// accessible name; missing, loading and failed artwork retain its dimensions.
class TrackArtwork extends StatelessWidget {
  const TrackArtwork({
    super.key,
    required this.track,
    this.size = 60,
    this.borderRadius = SoundifyShapes.md,
  }) : assert(size >= 0),
       assert(borderRadius >= 0);

  final Track track;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = track.coverUrl?.trim();
    final uri = url == null ? null : Uri.tryParse(url);
    final validUrl =
        uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;

    Widget placeholder() => _ArtworkPlaceholder(track: track, size: size);

    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox.square(
          dimension: size,
          child: validUrl
              ? Image.network(
                  url!,
                  key: ValueKey(url),
                  cacheWidth: artworkThumbnailCacheWidth(
                    size,
                    MediaQuery.maybeOf(context)?.devicePixelRatio ?? 1,
                  ),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  frameBuilder: (context, child, frame, synchronouslyLoaded) {
                    return SoundifyArtworkReveal(
                      ready: synchronouslyLoaded || frame != null,
                      synchronouslyLoaded: synchronouslyLoaded,
                      image: child,
                      placeholder: placeholder(),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => placeholder(),
                )
              : placeholder(),
        ),
      ),
    );
  }
}

class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder({required this.track, required this.size});

  final Track track;
  final double size;

  static const _palettes = [
    (SoundifyColors.featured, SoundifyColors.onFeatured),
    (SoundifyColors.latest, SoundifyColors.onLatest),
    (SoundifyColors.shortest, SoundifyColors.onShortest),
    (SoundifyColors.longest, SoundifyColors.onLongest),
    (SoundifyColors.allTracks, SoundifyColors.onAllTracks),
  ];

  (Color, Color) get _palette {
    final album = track.album?.trim() ?? '';
    final artist = track.artist?.trim() ?? '';
    final seed = album.isEmpty
        ? track.id
        : '${artist.toLowerCase()}\u0000${album.toLowerCase()}';
    // A bounded, deterministic hash: identical metadata produces the same
    // palette across runs, without relying on String.hashCode or randomness.
    var index = 0;
    for (final rune in seed.runes) {
      index = (index * 31 + rune) % _palettes.length;
    }
    return _palettes[index];
  }

  @override
  Widget build(BuildContext context) {
    final (background, accent) = _palette;
    final iconSize = math.min(size, (size * 0.34).clamp(12.0, 48.0).toDouble());
    return DecoratedBox(
      key: const ValueKey('track-artwork-placeholder'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [background, SoundifyColors.canvas],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use the actual available size, including when a narrow parent
          // constrains the requested artwork dimension.
          final side = math.min(constraints.maxWidth, constraints.maxHeight);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (side >= 80)
                for (final fraction in [0.84, 0.67, 0.50])
                  Center(
                    child: Container(
                      width: side * fraction,
                      height: side * fraction,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accent.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                  ),
              Center(
                child: Icon(
                  Icons.music_note,
                  size: math.min(iconSize, side),
                  color: accent,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
