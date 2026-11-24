import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tracks/data/models/track.dart';
import '../../data/playback_controller.dart';
import 'playback_controls.dart';

class TrackPlayButton extends ConsumerWidget {
  const TrackPlayButton({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final currentTrack = controller.currentTrack;

        final isCurrent = controller.currentTrackId == track.id;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isCurrent)
              FilledButton.icon(
                onPressed: controller.isBusy
                    ? null
                    : () => unawaited(controller.play(track)),
                icon: const Icon(Icons.play_arrow),
                label: const Text('پخش این آهنگ'),
              ),

            if (currentTrack != null) ...[
              const SizedBox(height: 16),

              Text(
                currentTrack.title ?? 'بدون عنوان',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 4),

              Text(
                'آهنگ ${(controller.currentIndex ?? 0) + 1}'
                ' از ${controller.queue.length}',
              ),

              const SizedBox(height: 16),

              PlaybackControls(controller: controller),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () {
                  context.push('/now-playing');
                },
                icon: const Icon(Icons.open_in_full),
                label: const Text('نمایش پخش‌کننده'),
              ),
            ],
          ],
        );
      },
    );
  }
}
