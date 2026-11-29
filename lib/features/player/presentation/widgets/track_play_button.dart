import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';

import '../../../tracks/data/models/track.dart';
import '../../data/playback_controller.dart';
import 'playback_transport.dart';
import 'player_gestures.dart';

/// Only controls the song being viewed. The mini-player owns global transport
/// and the full player owns seeking, queue navigation and stop.
class TrackPlayButton extends ConsumerWidget {
  const TrackPlayButton({super.key, required this.track});

  final Track track;

  Future<void> _activate(PlaybackController controller) async {
    if (controller.isBusy) return;
    playerSelectionFeedback();
    if (controller.currentTrackId != track.id) {
      await controller.play(track);
    } else if (controller.isPlaying) {
      await controller.pause();
    } else if (controller.canResume) {
      await controller.resume();
    } else if (controller.queue.isNotEmpty) {
      // A failed source load must not replace an existing playlist queue.
      await controller.playQueue(
        controller.queue,
        initialIndex: controller.currentIndex ?? 0,
      );
    } else {
      await controller.play(track);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final current = controller.currentTrackId == track.id;
        final busy = controller.isBusy;
        final playing = current && controller.isPlaying;
        final status = current ? playbackStatusMessage(controller) : null;
        final label = busy
            ? 'در حال آماده‌سازی موسیقی'
            : !current
            ? 'پخش این آهنگ'
            : playing
            ? 'توقف موقت این آهنگ'
            : controller.isCompleted
            ? 'پخش دوباره این آهنگ'
            : controller.canResume
            ? 'ادامه پخش این آهنگ'
            : 'تلاش مجدد برای پخش';

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              key: const ValueKey('track-detail-play'),
              onPressed: busy ? null : () => unawaited(_activate(controller)),
              style: FilledButton.styleFrom(enableFeedback: false),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SoundifySpacing.xs,
                children: [
                  ExcludeSemantics(
                    child: busy
                        ? const SoundifyBusyIndicator(size: 20)
                        : Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                  ),
                  Text(label, textAlign: TextAlign.center),
                ],
              ),
            ),
            if (status != null &&
                (!busy || controller.errorMessage != null)) ...[
              const SizedBox(height: SoundifySpacing.xs),
              Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: controller.errorMessage != null
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
