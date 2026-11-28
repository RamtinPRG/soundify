import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../playlists/providers/playlists_providers.dart';
import '../../../tracks/data/models/track.dart';
import '../../../tracks/providers/category_tracks_provider.dart';
import '../../../tracks/providers/tracks_providers.dart';
import '../../../tracks/providers/search_tracks_provider.dart';
import '../../data/favorites_repository.dart';
import '../../providers/favorites_providers.dart';

class FavoriteButton extends ConsumerStatefulWidget {
  const FavoriteButton({super.key, required this.track});

  final Track track;

  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton> {
  bool? _isFavorite;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.track.isFavorite;
  }

  @override
  void didUpdateWidget(FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track.id != widget.track.id ||
        oldWidget.track.isFavorite != widget.track.isFavorite) {
      _isFavorite = widget.track.isFavorite;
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

    return IconButton(
      tooltip: isFavorite == null
          ? 'وضعیت علاقه‌مندی نامشخص است'
          : isFavorite
          ? 'حذف از علاقه‌مندی‌ها'
          : 'افزودن به علاقه‌مندی‌ها',
      onPressed: _busy || isFavorite == null ? null : _toggleFavorite,
      icon: _busy
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              isFavorite == true ? Icons.favorite : Icons.favorite_border,
              color: isFavorite == true
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
    );
  }
}
