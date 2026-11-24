import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tracks/data/models/track.dart';
import '../../data/playback_controller.dart';

class TrackPlayButton extends ConsumerWidget {
  const TrackPlayButton({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final isCurrent = controller.currentTrackId == track.id;

        final isPlaying = isCurrent && controller.isPlaying;

        final isBusy = controller.isBusy;

        final isBuffering = isCurrent && controller.isBuffering;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton.icon(
              onPressed: isBusy
                  ? null
                  : () {
                      if (isPlaying) {
                        unawaited(controller.pause());
                      } else {
                        unawaited(controller.play(track));
                      }
                    },
              icon: isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              label: Text(
                isBusy
                    ? 'در حال آماده‌سازی'
                    : isPlaying
                    ? 'توقف موقت'
                    : 'پخش آهنگ',
              ),
            ),

            if (isBuffering) ...[
              const SizedBox(height: 8),
              const Text('در حال بارگذاری موسیقی...'),
            ],

            if (isCurrent && controller.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],

            if (isCurrent) ...[
              const SizedBox(height: 8),

              TextButton.icon(
                onPressed: isBusy ? null : () => unawaited(controller.stop()),
                icon: const Icon(Icons.stop),
                label: const Text('توقف پخش'),
              ),
            ],
          ],
        );
      },
    );
  }
}
