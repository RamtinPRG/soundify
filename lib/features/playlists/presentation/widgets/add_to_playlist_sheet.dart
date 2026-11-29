import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/widgets/soundify_snackbar.dart';

import '../../data/models/playlist.dart';
import '../../data/repositories/playlists_repository.dart';
import '../../providers/playlists_providers.dart';

class AddToPlaylistButton extends StatelessWidget {
  const AddToPlaylistButton({super.key, required this.trackId});

  final String trackId;

  Future<void> _openSheet(BuildContext context) async {
    final playlistName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      sheetAnimationStyle: SoundifyMotion.overlayStyleOf(context),
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => AddToPlaylistSheet(trackId: trackId),
    );

    if (!context.mounted || playlistName == null) return;

    showSoundifyMessage(context, 'آهنگ به پلی‌لیست «$playlistName» اضافه شد');
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _openSheet(context),
      icon: const Icon(Icons.playlist_add),
      label: const Text('افزودن به پلی‌لیست'),
    );
  }
}

class AddToPlaylistSheet extends ConsumerStatefulWidget {
  const AddToPlaylistSheet({super.key, required this.trackId});

  final String trackId;

  @override
  ConsumerState<AddToPlaylistSheet> createState() => _AddToPlaylistSheetState();
}

class _AddToPlaylistSheetState extends ConsumerState<AddToPlaylistSheet> {
  int _page = 1;
  int? _addingToPlaylistId;

  Future<void> _addTrack(Playlist playlist) async {
    if (_addingToPlaylistId != null) return;

    setState(() {
      _addingToPlaylistId = playlist.id;
    });

    try {
      await ref
          .read(playlistsRepositoryProvider)
          .addTrack(playlist.id, widget.trackId);

      if (!mounted) return;

      ref.invalidate(playlistDetailsProvider(playlist.id));
      ref.invalidate(playlistsProvider);

      Navigator.of(context).pop(playlist.name);
    } catch (_) {
      if (!mounted) return;

      showSoundifyMessage(
        context,
        'افزودن آهنگ انجام نشد. ممکن است آهنگ از قبل در پلی‌لیست باشد.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _addingToPlaylistId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final playlists = ref.watch(playlistsProvider(_page));

    final busy = _addingToPlaylistId != null;

    return PopScope(
      canPop: !busy,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Column(
          children: [
            ListTile(
              title: const Text(
                'انتخاب پلی‌لیست',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('آهنگ به انتهای پلی‌لیست اضافه می‌شود'),
              trailing: IconButton(
                tooltip: 'بستن',
                onPressed: busy ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ),

            const Divider(),

            Expanded(
              child: playlists.when(
                loading: () => const Center(child: CircularProgressIndicator()),

                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('دریافت پلی‌لیست‌ها انجام نشد'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: busy
                            ? null
                            : () => ref.invalidate(playlistsProvider(_page)),
                        icon: const Icon(Icons.refresh),
                        label: const Text('تلاش مجدد'),
                      ),
                    ],
                  ),
                ),

                data: (result) {
                  if (result.results.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'پلی‌لیستی پیدا نشد.\n'
                          'از کتابخانه یک پلی‌لیست بسازید.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: result.results.length,
                          itemBuilder: (context, index) {
                            final playlist = result.results[index];

                            final adding = _addingToPlaylistId == playlist.id;

                            return ListTile(
                              leading: const Icon(Icons.queue_music),
                              title: Text(playlist.name),
                              subtitle: Text(
                                '${playlist.trackCount ?? 0} آهنگ',
                              ),
                              trailing: adding
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_circle_outline),
                              enabled: !busy,
                              onTap: busy ? null : () => _addTrack(playlist),
                            );
                          },
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            OutlinedButton(
                              onPressed: busy || _page <= 1
                                  ? null
                                  : () {
                                      setState(() => _page--);
                                    },
                              child: const Text('قبلی'),
                            ),

                            Text('صفحه $_page'),

                            FilledButton(
                              onPressed: busy || !result.hasNextPage
                                  ? null
                                  : () {
                                      setState(() => _page++);
                                    },
                              child: const Text('بعدی'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
