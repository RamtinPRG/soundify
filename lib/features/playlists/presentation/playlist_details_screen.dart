import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_app_bar.dart';

import '../providers/playlists_providers.dart';
import '../../tracks/presentation/track_formatters.dart';
import '../../tracks/presentation/widgets/track_artwork.dart';
import 'widgets/playlist_management_actions.dart';
import 'widgets/remove_from_playlist_button.dart';
import '../../player/data/playback_controller.dart';
import '../../player/presentation/widgets/mini_player.dart';

class PlaylistDetailsScreen extends ConsumerWidget {
  const PlaylistDetailsScreen({super.key, required this.playlistId});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(playlistDetailsProvider(playlistId));

    return Scaffold(
      appBar: SoundifyAppBar(context: context, title: 'جزئیات پلی‌لیست'),
      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 16),
              const Text('دریافت پلی‌لیست با مشکل مواجه شد'),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  ref.invalidate(playlistDetailsProvider(playlistId));
                },
                icon: const Icon(Icons.refresh),
                label: const Text('تلاش مجدد'),
              ),
            ],
          ),
        ),
        data: (detail) => RefreshIndicator(
          onRefresh: () async {
            try {
              final refreshFuture = ref.refresh(
                playlistDetailsProvider(playlistId).future,
              );
              await refreshFuture;
            } catch (_) {
              // The provider displays the error state.
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              // Playlist header
              const Center(child: Icon(Icons.queue_music, size: 88)),

              const SizedBox(height: 20),

              Text(
                detail.playlist.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              if (detail.playlist.description != null &&
                  detail.playlist.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    detail.playlist.description!,
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 12),

              Text(
                '${detail.playlist.trackCount ?? detail.tracks.length} آهنگ',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),

              const SizedBox(height: 24),

              PlaylistManagementActions(playlist: detail.playlist),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 12),

              if (detail.tracks.isNotEmpty) ...[
                const SizedBox(height: 16),

                Center(
                  child: FilledButton.icon(
                    onPressed: () async {
                      final tracks = detail.tracks
                          .map((item) => item.track)
                          .toList(growable: false);

                      final controller = ref.read(playbackControllerProvider);

                      if (controller.isBusy) return;

                      await controller.playQueue(tracks);

                      if (!context.mounted) return;

                      if (!controller.canResume ||
                          controller.errorMessage != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              controller.errorMessage ??
                                  'آماده‌سازی صف پخش انجام نشد',
                            ),
                          ),
                        );

                        return;
                      }

                      context.push('/now-playing');
                    },

                    icon: const Icon(Icons.play_arrow),
                    label: const Text('پخش همه آهنگ‌ها'),
                  ),
                ),

                const SizedBox(height: 16),
              ],

              Text(
                'آهنگ‌های پلی‌لیست',
                style: Theme.of(context).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (detail.tracks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('این پلی‌لیست هنوز آهنگی ندارد')),
                ),

              for (final item in detail.tracks)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: TrackArtwork(track: item.track, size: 56),
                  title: Text(
                    item.track.title ?? 'بدون عنوان',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.track.artist ?? 'هنرمند نامشخص',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          formatTrackDuration(item.track.durationSeconds),
                        ),
                      ),

                      const SizedBox(width: 4),

                      RemoveFromPlaylistButton(
                        playlistId: playlistId,
                        trackId: item.track.id,
                      ),
                    ],
                  ),

                  onTap: () {
                    context.push(
                      '/tracks/${Uri.encodeComponent(item.track.id)}',
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
