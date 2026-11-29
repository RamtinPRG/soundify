import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/motion.dart';

import '../artwork_palette.dart';

/// Paints behind the player independently of the scroll view and controls.
/// Only a change in the canonical artwork URL starts another palette request.
class ArtworkBackdrop extends StatefulWidget {
  const ArtworkBackdrop({super.key, required this.coverUrl, this.cache});

  final String? coverUrl;
  final ArtworkPaletteCache? cache;

  @override
  State<ArtworkBackdrop> createState() => _ArtworkBackdropState();
}

class _ArtworkBackdropState extends State<ArtworkBackdrop> {
  Future<Color?>? _future;

  ArtworkPaletteCache get _cache => widget.cache ?? ArtworkPaletteCache.shared;

  void _resolve() {
    final url = artworkPaletteUrl(widget.coverUrl);
    _future = url == null ? null : _cache.colorFor(url);
  }

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(covariant ArtworkBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (artworkPaletteUrl(oldWidget.coverUrl) !=
            artworkPaletteUrl(widget.coverUrl) ||
        oldWidget.cache != widget.cache) {
      _resolve();
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: FutureBuilder<Color?>(
        future: _future,
        builder: (context, snapshot) {
          // FutureBuilder retains the previous snapshot while a replacement
          // future is pending. Ignore that data to avoid stale cover colors.
          final seed = snapshot.connectionState == ConnectionState.done
              ? snapshot.data
              : _cache.cachedColor(widget.coverUrl);
          return AnimatedContainer(
            key: const ValueKey('now-playing-backdrop'),
            duration: SoundifyMotion.durationOf(
              context,
              SoundifyMotion.atmospheric,
            ),
            curve: SoundifyMotion.curve,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [artworkBackgroundTint(seed), SoundifyColors.canvas],
              ),
            ),
          );
        },
      ),
    ),
  );
}
