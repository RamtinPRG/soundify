import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../player/data/playback_controller.dart';
import '../../player/presentation/widgets/mini_player.dart';
import '../../tracks/presentation/widgets/soundify_track_tile.dart';
import '../data/models/playlist_detail.dart';
import '../providers/playlists_providers.dart';
import 'widgets/playlist_header.dart';
import 'widgets/playlist_management_actions.dart';
import 'widgets/remove_from_playlist_button.dart';

class PlaylistDetailsScreen extends ConsumerWidget {
  const PlaylistDetailsScreen({super.key, required this.playlistId});

  final int playlistId;

  Future<void> _playAll(
    BuildContext context,
    PlaybackController controller,
    PlaylistDetail detail,
  ) async {
    if (controller.isBusy || detail.tracks.isEmpty) return;
    await controller.playQueue(
      detail.tracks.map((item) => item.track).toList(growable: false),
    );
    if (!context.mounted) return;
    if (!controller.canResume || controller.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.errorMessage ?? 'آماده‌سازی صف پخش انجام نشد',
          ),
        ),
      );
      return;
    }
    context.push('/now-playing');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = playlistDetailsProvider(playlistId);
    final details = ref.watch(provider);
    final playback = ref.watch(playbackControllerProvider);
    return Scaffold(
      appBar: SoundifyAppBar(context: context, title: 'جزئیات پلی‌لیست'),
      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),
      body: SoundifyContentWidth(
        maxWidth: SoundifySizing.browsingContentMaxWidth,
        child: details.when(
          loading: () => const SingleChildScrollView(
            padding: EdgeInsets.all(SoundifySpacing.md),
            child: SoundifyTrackListSkeleton(),
          ),
          error: (error, stackTrace) => Center(
            child: SingleChildScrollView(
              child: SoundifyErrorState(
                title: 'دریافت پلی‌لیست با مشکل مواجه شد',
                onRetry: () => ref.invalidate(provider),
              ),
            ),
          ),
          data: (detail) => RefreshIndicator(
            onRefresh: () async {
              try {
                final refreshFuture = ref.refresh(provider.future);
                await refreshFuture;
              } catch (_) {
                // The provider displays the error state.
              }
            },
            child: CustomScrollView(
              key: PageStorageKey('playlist-details-$playlistId'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(SoundifySpacing.md),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PlaylistHeader(detail: detail),
                        const SizedBox(height: SoundifySpacing.md),
                        if (detail.tracks.isNotEmpty) ...[
                          ListenableBuilder(
                            listenable: playback,
                            builder: (context, child) => FilledButton.icon(
                              onPressed: playback.isBusy
                                  ? null
                                  : () => _playAll(context, playback, detail),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('پخش همه آهنگ‌ها'),
                            ),
                          ),
                          const SizedBox(height: SoundifySpacing.xs),
                        ],
                        PlaylistManagementActions(playlist: detail.playlist),
                        const Divider(),
                        const SizedBox(height: SoundifySpacing.xs),
                        const SoundifySectionHeader(title: 'آهنگ‌های پلی‌لیست'),
                      ],
                    ),
                  ),
                ),
                if (detail.tracks.isEmpty)
                  const SliverToBoxAdapter(
                    child: SoundifyEmptyState(
                      title: 'این پلی‌لیست هنوز آهنگی ندارد',
                      description:
                          'از صفحه جزئیات آهنگ، آن را به پلی‌لیست اضافه کنید.',
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    SoundifySpacing.md,
                    0,
                    SoundifySpacing.md,
                    SoundifySpacing.lg,
                  ),
                  sliver: SliverList.builder(
                    itemCount: detail.tracks.length,
                    itemBuilder: (context, index) {
                      final item = detail.tracks[index];
                      return SoundifyTrackTile(
                        key: ValueKey('playlist-track-${item.track.id}-$index'),
                        track: item.track,
                        action: RemoveFromPlaylistButton(
                          playlistId: playlistId,
                          trackId: item.track.id,
                        ),
                        onTap: () => context.push(
                          '/tracks/${Uri.encodeComponent(item.track.id)}',
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
