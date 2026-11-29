import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/responsive_layout.dart';
import '../../../core/design_system/sizing.dart';
import '../../../core/widgets/soundify_content_width.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/presentation/widgets/track_artwork.dart';
import '../../tracks/presentation/track_formatters.dart';
import '../data/playback_controller.dart';
import 'widgets/playback_controls.dart';
import 'widgets/playback_equalizer.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('در حال پخش'), centerTitle: true),
      body: SafeArea(
        child: SoundifyContentWidth(
          maxWidth: SoundifySizing.playerContentMaxWidth,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              final track = controller.currentTrack;

              if (track == null) {
                return const _EmptyPlayer();
              }

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _TrackHeader(track: track),

                          const SizedBox(height: 24),

                          PlaybackEqualizer(
                            key: ValueKey(controller.currentTrackId),
                            active:
                                controller.isPlaying &&
                                !controller.isBusy &&
                                !controller.isBuffering &&
                                !controller.isCompleted,
                          ),

                          const SizedBox(height: 16),

                          PlaybackControls(controller: controller, large: true),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: Divider()),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'صف پخش',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${(controller.currentIndex ?? 0) + 1}'
                            ' از ${controller.queue.length}',
                          ),
                        ],
                      ),
                    ),
                  ),

                  SliverList.builder(
                    itemCount: controller.queue.length,
                    itemBuilder: (context, index) {
                      final item = controller.queue[index];

                      return _QueueTrackTile(
                        track: item,
                        index: index,
                        selected: index == controller.currentIndex,
                        isPlaying: controller.isPlaying,
                        onTap: controller.isBusy
                            ? null
                            : () => unawaited(controller.jumpTo(index)),
                      );
                    },
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TrackHeader extends StatelessWidget {
  const _TrackHeader({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size = SoundifyLayout.artworkSize(
              availableWidth: constraints.maxWidth,
              maximum: SoundifySizing.playerArtworkMax,
              viewportHeight: MediaQuery.sizeOf(context).height,
            );

            return TrackArtwork(track: track, size: size);
          },
        ),

        const SizedBox(height: 24),

        Text(
          track.title ?? 'بدون عنوان',
          key: const ValueKey('now-playing-title'),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          track.artist ?? 'هنرمند نامشخص',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        if (track.album != null && track.album!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              track.album!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}

class _QueueTrackTile extends StatelessWidget {
  const _QueueTrackTile({
    required this.track,
    required this.index,
    required this.selected,
    required this.isPlaying,
    required this.onTap,
  });

  final Track track;
  final int index;
  final bool selected;
  final bool isPlaying;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('queue-item-$index'),
      selected: selected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer
          .withValues(alpha: 0.25),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: TrackArtwork(track: track, size: 48),
      title: Text(
        track.title ?? 'بدون عنوان',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        track.artist ?? 'هنرمند نامشخص',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: selected
          ? Icon(
              isPlaying ? Icons.equalizer : Icons.pause_circle_outline,
              color: Theme.of(context).colorScheme.primary,
            )
          : Directionality(
              textDirection: TextDirection.ltr,
              child: Text(formatTrackDuration(track.durationSeconds)),
            ),
      onTap: onTap,
    );
  }
}

class _EmptyPlayer extends StatelessWidget {
  const _EmptyPlayer();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.music_note_outlined, size: 72),
            SizedBox(height: 24),
            Text('هیچ آهنگی در حال پخش نیست', textAlign: TextAlign.center),
            SizedBox(height: 8),
            Text(
              'برای شروع، یک آهنگ یا پلی‌لیست انتخاب کنید.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
