import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _editPlaylist() async {
    if (_busy) return;

    final form = await showDialog<PlaylistFormData>(
      context: context,
      builder: (context) => PlaylistFormDialog(playlist: widget.playlist),
    );

    if (!mounted || form == null) return;

    setState(() => _busy = true);

    try {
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
      _showMessage('ذخیره تغییرات انجام نشد');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _deletePlaylist() async {
    if (_busy) return;

    final confirmed = await showDialog<bool>(
      context: context,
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

      _showMessage('حذف پلی‌لیست انجام نشد');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _editPlaylist,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('ویرایش'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _busy ? null : _deletePlaylist,
            icon: const Icon(Icons.delete_outline),
            label: const Text('حذف'),
          ),
        ),
      ],
    );
  }
}
