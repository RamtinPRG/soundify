import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/sizing.dart';

import '../../../search/presentation/artist_search_provider.dart';

import '../../../playlists/providers/playlists_providers.dart';
import '../../../tracks/data/models/track.dart';
import '../../../tracks/providers/category_tracks_provider.dart';
import '../../../tracks/providers/tracks_providers.dart';
import '../../../tracks/providers/search_tracks_provider.dart';
import '../../data/favorites_repository.dart';
import '../../providers/favorites_providers.dart';

class FavoriteButton extends ConsumerStatefulWidget {
  const FavoriteButton({super.key, required this.track, this.knownFavorite});

  final Track track;
  // A row in the favorites collection is known to be a favorite even if
  // the endpoint omits is_favorite.
  final bool? knownFavorite;

  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton> {
  bool? _isFavorite;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.knownFavorite ?? widget.track.isFavorite;
  }

  @override
  void didUpdateWidget(FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track.id != widget.track.id ||
        oldWidget.track.isFavorite != widget.track.isFavorite ||
        oldWidget.knownFavorite != widget.knownFavorite) {
      _isFavorite = widget.knownFavorite ?? widget.track.isFavorite;
    }
  }

  Future<void> _toggleFavorite() async {
    if (_busy || _isFavorite == null) return;

    final wasFavorite = _isFavorite!;
    final trackId = widget.track.id;
    final repository = ref.read(favoritesRepositoryProvider);

    setState(() => _busy = true);

    try {
      if (wasFavorite) {
        await repository.removeFavorite(trackId);
      } else {
        await repository.addFavorite(trackId);
      }

      if (!mounted) return;

      if (widget.track.id == trackId) {
        setState(() {
          _isFavorite = !wasFavorite;
        });
      }

      // Refresh data that may contain this track.
      ref.invalidate(trackDetailsProvider(trackId));
      ref.invalidate(latestTracksProvider);
      ref.invalidate(featuredTracksProvider);
      ref.invalidate(searchTracksProvider);
      ref.invalidate(artistSearchTracksProvider);
      ref.invalidate(favoriteTracksProvider);
      ref.invalidate(categoryTracksProvider);
      ref.invalidate(playlistDetailsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasFavorite
                ? 'آهنگ از علاقه‌مندی‌ها حذف شد'
                : 'آهنگ به علاقه‌مندی‌ها اضافه شد',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تغییر علاقه‌مندی انجام نشد. دوباره تلاش کنید.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = _isFavorite;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      toggled: isFavorite,
      child: IconButton(
        tooltip: isFavorite == null
            ? 'وضعیت علاقه‌مندی نامشخص است'
            : isFavorite
            ? 'حذف از علاقه‌مندی‌ها'
            : 'افزودن به علاقه‌مندی‌ها',
        onPressed: _busy || isFavorite == null ? null : _toggleFavorite,
        style: IconButton.styleFrom(
          minimumSize: const Size.square(SoundifySizing.touchTarget),
        ),
        icon: AnimatedSwitcher(
          duration: SoundifyMotion.durationOf(context, SoundifyMotion.standard),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: animation.drive(Tween<double>(begin: 0.85, end: 1)),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: _busy
              ? reducedMotion
                    ? const Icon(
                        Icons.hourglass_empty_rounded,
                        key: ValueKey('favorite-busy-static'),
                      )
                    : const SizedBox.square(
                        key: ValueKey('favorite-busy'),
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
              : Icon(
                  isFavorite == true ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(isFavorite),
                  color: isFavorite == true ? SoundifyColors.favorite : null,
                ),
        ),
      ),
    );
  }
}
