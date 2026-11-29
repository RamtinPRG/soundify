import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';
import 'package:soundify/core/widgets/soundify_snackbar.dart';

import '../../data/repositories/playlists_repository.dart';
import '../../providers/playlists_providers.dart';

class RemoveFromPlaylistButton extends ConsumerStatefulWidget {
  const RemoveFromPlaylistButton({
    super.key,
    required this.playlistId,
    required this.trackId,
  });

  final int playlistId;
  final String trackId;

  @override
  ConsumerState<RemoveFromPlaylistButton> createState() =>
      _RemoveFromPlaylistButtonState();
}

class _RemoveFromPlaylistButtonState
    extends ConsumerState<RemoveFromPlaylistButton> {
  bool _busy = false;

  Future<void> _removeTrack() async {
    if (_busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: SoundifyMotion.overlayStyleOf(context),
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف آهنگ'),
        content: const Text(
          'آیا می‌خواهید این آهنگ را از پلی‌لیست حذف کنید؟ '
          'خود آهنگ از سرویس حذف نخواهد شد.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() => _busy = true);

    try {
      await ref
          .read(playlistsRepositoryProvider)
          .removeTrack(widget.playlistId, widget.trackId);

      if (!mounted) return;

      // Refresh the playlist and its track count.
      ref.invalidate(playlistDetailsProvider(widget.playlistId));
      ref.invalidate(playlistsProvider);

      showSoundifyMessage(context, 'آهنگ از پلی‌لیست حذف شد');
    } catch (_) {
      if (!mounted) return;

      showSoundifyMessage(
        context,
        'حذف آهنگ انجام نشد. دوباره تلاش کنید.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'حذف از پلی‌لیست',
      onPressed: _busy ? null : _removeTrack,
      icon: _busy
          ? const SoundifyBusyIndicator(size: 20, label: 'در حال حذف آهنگ')
          : const Icon(Icons.remove_circle_outline),
    );
  }
}
