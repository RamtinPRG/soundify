import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tracks/data/models/track.dart';
import '../../../tracks/presentation/track_formatters.dart';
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
        final currentTrack = controller.currentTrack;

        final isCurrent = controller.currentTrackId == track.id;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Let the user play the track currently
            // being viewed, even if another is playing.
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
                'در حال پخش: '
                '${currentTrack.title ?? "بدون عنوان"}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 4),

              Text(
                'آهنگ ${(controller.currentIndex ?? 0) + 1}'
                ' از ${controller.queue.length}',
              ),

              if (controller.isBuffering) ...[
                const SizedBox(height: 8),
                const Text('در حال بارگذاری...'),
              ],

              const SizedBox(height: 16),

              _PlaybackSeekBar(controller: controller),

              const SizedBox(height: 12),

              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  IconButton(
                    tooltip: 'آهنگ قبلی',
                    onPressed: !controller.isBusy && controller.hasPrevious
                        ? () => unawaited(controller.previous())
                        : null,
                    icon: const Icon(Icons.skip_previous, size: 32),
                  ),

                  IconButton.filled(
                    tooltip: controller.isPlaying ? 'توقف موقت' : 'پخش',
                    onPressed: controller.isBusy
                        ? null
                        : () => unawaited(
                            controller.isPlaying
                                ? controller.pause()
                                : controller.resume(),
                          ),
                    icon: Icon(
                      controller.isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 32,
                    ),
                  ),

                  IconButton(
                    tooltip: 'آهنگ بعدی',
                    onPressed: !controller.isBusy && controller.hasNext
                        ? () => unawaited(controller.next())
                        : null,
                    icon: const Icon(Icons.skip_next, size: 32),
                  ),

                  IconButton(
                    tooltip: 'توقف پخش',
                    onPressed: controller.isBusy
                        ? null
                        : () => unawaited(controller.stop()),
                    icon: const Icon(Icons.stop_circle_outlined, size: 30),
                  ),
                ],
              ),
            ],

            if (controller.isBusy && currentTrack == null)
              const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),

            if (controller.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                controller.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PlaybackSeekBar extends StatefulWidget {
  const _PlaybackSeekBar({required this.controller});

  final PlaybackController controller;

  @override
  State<_PlaybackSeekBar> createState() => _PlaybackSeekBarState();
}

class _PlaybackSeekBarState extends State<_PlaybackSeekBar> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final duration = widget.controller.duration;
    final position = widget.controller.position;

    final durationMs = duration?.inMilliseconds ?? 0;
    final maxMs = durationMs > 0 ? durationMs.toDouble() : 1.0;

    final currentMs = (_dragValue ?? position.inMilliseconds.toDouble())
        .clamp(0.0, maxMs)
        .toDouble();

    final shownPosition = _dragValue == null
        ? position
        : Duration(milliseconds: currentMs.round());

    return Column(
      children: [
        Slider(
          min: 0,
          max: maxMs,
          value: currentMs,
          onChanged: durationMs <= 0 || widget.controller.isBusy
              ? null
              : (value) {
                  setState(() => _dragValue = value);
                },
          onChangeEnd: durationMs <= 0
              ? null
              : (value) {
                  setState(() => _dragValue = null);

                  unawaited(
                    widget.controller.seek(
                      Duration(milliseconds: value.round()),
                    ),
                  );
                },
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatTrackDuration(shownPosition.inSeconds)),
                Text(formatTrackDuration(duration?.inSeconds)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
