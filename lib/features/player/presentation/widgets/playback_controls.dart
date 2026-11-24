import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../tracks/presentation/track_formatters.dart';
import '../../data/playback_controller.dart';

class PlaybackControls extends StatelessWidget {
  const PlaybackControls({
    super.key,
    required this.controller,
    this.large = false,
  });

  final PlaybackController controller;
  final bool large;

  Future<void> _togglePlayback() async {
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
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final hasTrack = controller.currentTrack != null;
        final busy = controller.isBusy;
        final playing = controller.isPlaying;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlaybackSeekBar(
              key: ValueKey(controller.currentIndex),
              controller: controller,
            ),

            const SizedBox(height: 12),

            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'آهنگ قبلی',
                    onPressed: !busy && controller.hasPrevious
                        ? () => unawaited(controller.previous())
                        : null,
                    iconSize: large ? 36 : 28,
                    icon: const Icon(Icons.skip_previous),
                  ),

                  SizedBox(width: large ? 16 : 8),

                  IconButton.filled(
                    tooltip: playing ? 'توقف موقت' : 'پخش',
                    onPressed: busy || !hasTrack
                        ? null
                        : () => unawaited(_togglePlayback()),
                    iconSize: large ? 42 : 28,
                    padding: EdgeInsets.all(large ? 20 : 12),
                    icon: busy
                        ? SizedBox(
                            width: large ? 42 : 28,
                            height: large ? 42 : 28,
                            child: const CircularProgressIndicator(
                              strokeWidth: 3,
                            ),
                          )
                        : Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                  ),

                  SizedBox(width: large ? 16 : 8),

                  IconButton(
                    tooltip: 'آهنگ بعدی',
                    onPressed: !busy && controller.hasNext
                        ? () => unawaited(controller.next())
                        : null,
                    iconSize: large ? 36 : 28,
                    icon: const Icon(Icons.skip_next),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            if (controller.isBuffering)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('در حال بارگذاری موسیقی...'),
              ),

            if (controller.errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  controller.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),

            if (hasTrack)
              TextButton.icon(
                onPressed: busy ? null : () => unawaited(controller.stop()),
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text('توقف پخش'),
              ),
          ],
        );
      },
    );
  }
}

class PlaybackSeekBar extends StatefulWidget {
  const PlaybackSeekBar({super.key, required this.controller});

  final PlaybackController controller;

  @override
  State<PlaybackSeekBar> createState() => _PlaybackSeekBarState();
}

class _PlaybackSeekBarState extends State<PlaybackSeekBar> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final duration = controller.duration;

    final durationMs = duration?.inMilliseconds ?? 0;

    final maxMs = durationMs > 0 ? durationMs.toDouble() : 1.0;

    final currentMs =
        (_dragValue ?? controller.position.inMilliseconds.toDouble())
            .clamp(0.0, maxMs)
            .toDouble();

    final shownPosition = Duration(milliseconds: currentMs.round());

    final canSeek =
        durationMs > 0 && controller.canResume && !controller.isBusy;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Slider(
            min: 0,
            max: maxMs,
            value: currentMs,
            onChanged: canSeek
                ? (value) {
                    setState(() => _dragValue = value);
                  }
                : null,
            onChangeEnd: canSeek
                ? (value) {
                    setState(() => _dragValue = null);

                    unawaited(
                      controller.seek(Duration(milliseconds: value.round())),
                    );
                  }
                : null,
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatTrackDuration(shownPosition.inSeconds)),
                Text(formatTrackDuration(duration?.inSeconds)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
