import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tracks/presentation/widgets/track_artwork.dart';
import '../../data/playback_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key, this.respectBottomInset = false});

  final bool respectBottomInset;

  Future<void> _togglePlayback(PlaybackController controller) async {
    if (controller.isBusy) return;

    if (controller.isPlaying) {
      await controller.pause();
    } else if (controller.canResume) {
      await controller.resume();
    } else if (controller.queue.isNotEmpty) {
      await controller.playQueue(
        controller.queue,
        initialIndex: controller.currentIndex ?? 0,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final track = controller.currentTrack;

        // Hide the mini-player when the queue is empty.
        if (track == null) {
          return const SizedBox.shrink();
        }

        final theme = Theme.of(context);
        final colors = theme.colorScheme;

        final playing = controller.isPlaying;
        final busy = controller.isBusy;
        final buffering = controller.isBuffering;

        final durationMs = controller.duration?.inMilliseconds ?? 0;

        final positionMs = controller.position.inMilliseconds;

        final progress = durationMs > 0
            ? (positionMs / durationMs).clamp(0.0, 1.0).toDouble()
            : 0.0;

        final content = Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Material(
            key: const ValueKey('mini-player'),
            color: colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    children: [
                      // Artwork and metadata open Now Playing.
                      Expanded(
                        child: InkWell(
                          key: const ValueKey('mini-player-open'),
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            context.push('/now-playing');
                          },
                          child: Row(
                            children: [
                              TrackArtwork(track: track, size: 48),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      track.title ?? 'بدون عنوان',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      controller.errorMessage ??
                                          track.artist ??
                                          'هنرمند نامشخص',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color:
                                                controller.errorMessage != null
                                                ? colors.error
                                                : colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Transport controls.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: playing ? 'توقف موقت' : 'پخش',
                              onPressed: busy
                                  ? null
                                  : () =>
                                        unawaited(_togglePlayback(controller)),
                              icon: busy
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      playing
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      size: 30,
                                    ),
                            ),

                            IconButton(
                              tooltip: 'آهنگ بعدی',
                              onPressed: !busy && controller.hasNext
                                  ? () => unawaited(controller.next())
                                  : null,
                              icon: const Icon(
                                Icons.skip_next_rounded,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Passive playback progress indicator.
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: LinearProgressIndicator(
                    value: busy || buffering ? null : progress,
                    minHeight: 3,
                    backgroundColor: colors.surfaceContainerHighest,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        );

        return respectBottomInset
            ? SafeArea(top: false, child: content)
            : content;
      },
    );
  }
}
