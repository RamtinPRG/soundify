import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/widgets/soundify_snackbar.dart';

import '../../data/models/playlist.dart';
import '../../data/repositories/playlists_repository.dart';
import '../../providers/playlists_providers.dart';
import 'playlist_form_dialog.dart';

class PlaylistManagementActions extends ConsumerStatefulWidget {
  const PlaylistManagementActions({super.key, required this.playlist});

  final Playlist playlist;

  @override
  ConsumerState<PlaylistManagementActions> createState() =>
      _PlaylistManagementActionsState();
}

class _PlaylistManagementActionsState
    extends ConsumerState<PlaylistManagementActions> {
  bool _busy = false;

  void _showMessage(String message, {bool error = false}) {
    showSoundifyMessage(context, message, error: error);
  }

  Future<void> _editPlaylist() async {
    if (_busy) return;

    setState(() => _busy = true);
    try {
      final form = await showDialog<PlaylistFormData>(
        context: context,
        animationStyle: SoundifyMotion.overlayStyleOf(context),
        builder: (context) => PlaylistFormDialog(playlist: widget.playlist),
      );

      if (!mounted || form == null) return;
      await ref
          .read(playlistsRepositoryProvider)
          .updatePlaylist(
            widget.playlist.id,
            name: form.name,
            description: form.description,
            isPublic: form.isPublic,
          );

      if (!mounted) return;

      ref.invalidate(playlistsProvider);
      ref.invalidate(playlistDetailsProvider(widget.playlist.id));

      _showMessage('تغییرات پلی‌لیست ذخیره شد');
    } catch (_) {
      if (!mounted) return;
      _showMessage('ذخیره تغییرات انجام نشد', error: true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _deletePlaylist() async {
    if (_busy) return;

    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        animationStyle: SoundifyMotion.overlayStyleOf(context),
        builder: (dialogContext) => AlertDialog(
          title: const Text('حذف پلی‌لیست'),
          content: Text(
            'آیا از حذف «${widget.playlist.name}» مطمئن هستید؟ '
            'این عملیات قابل بازگشت نیست.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('حذف'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;
      await ref
          .read(playlistsRepositoryProvider)
          .deletePlaylist(widget.playlist.id);

      if (!mounted) return;

      ref.invalidate(playlistsProvider);
      ref.invalidate(playlistDetailsProvider(widget.playlist.id));

      // Return to the Library after deletion.
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/library');
      }
    } catch (_) {
      if (!mounted) return;

      _showMessage('حذف پلی‌لیست انجام نشد', error: true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: PopupMenuButton<_PlaylistAction>(
        tooltip: 'گزینه‌های پلی‌لیست',
        enabled: !_busy,
        icon: const Icon(Icons.more_horiz),
        onSelected: (action) async {
          switch (action) {
            case _PlaylistAction.edit:
              await _editPlaylist();
            case _PlaylistAction.delete:
              await _deletePlaylist();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: _PlaylistAction.edit,
            child: ListTile(
              leading: Icon(Icons.edit_outlined),
              title: Text('ویرایش'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          PopupMenuItem(
            value: _PlaylistAction.delete,
            child: ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'حذف',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PlaylistAction { edit, delete }
