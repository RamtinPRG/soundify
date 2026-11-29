import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';

import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/widgets/track_artwork.dart';

/// Only the two player surfaces participate in this shared-element flight.
/// Catalog artwork and queue thumbnails must not use this Hero tag.
class PlayerArtworkHero extends StatelessWidget {
  const PlayerArtworkHero({
    super.key,
    required this.track,
    required this.size,
    required this.borderRadius,
    this.artworkKey,
  });

  final Track track;
  final double size;
  final double borderRadius;
  final Key? artworkKey;

  @override
  Widget build(BuildContext context) {
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(
        key: ValueKey(track.id),
        tag: ('soundify-player-artwork', track.id),
        // A separate shuttle avoids reusing keys from either route.
        flightShuttleBuilder: (context, animation, direction, from, to) {
          return ExcludeSemantics(
            child: LayoutBuilder(
              key: const ValueKey('player-artwork-flight'),
              builder: (context, constraints) {
                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    // Hero's route animation goes 0 -> 1 on push and
                    // 1 -> 0 on pop, so the same radius tween reverses.
                    final radius = lerpDouble(
                      SoundifyShapes.sm,
                      SoundifyShapes.xl,
                      animation.value,
                    )!;
                    return TrackArtwork(
                      track: track,
                      size: constraints.biggest.shortestSide,
                      borderRadius: radius,
                    );
                  },
                );
              },
            ),
          );
        },
        child: TrackArtwork(
          key: artworkKey,
          track: track,
          size: size,
          borderRadius: borderRadius,
        ),
      ),
    );
  }
}
