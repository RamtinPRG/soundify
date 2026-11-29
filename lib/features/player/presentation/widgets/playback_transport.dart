import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';

import '../../data/playback_controller.dart';
import 'player_gestures.dart';

/// Both players communicate the same state, with errors taking precedence.
String? playbackStatusMessage(PlaybackController controller) =>
    controller.errorMessage ??
    (controller.isBusy
        ? 'در حال آماده‌سازی موسیقی'
        : controller.isBuffering
        ? 'در حال بارگذاری موسیقی'
        : null);

/// The parent listens to the controller. This widget owns only transport
/// presentation and delegates all playback operations to the controller.
class PlaybackTransport extends StatelessWidget {
  const PlaybackTransport({
    super.key,
    required this.controller,
    this.compact = false,
    this.large = false,
  });

  final PlaybackController controller;
  final bool compact;
  final bool large;

  Future<void> _togglePlayback() async {
    if (controller.isBusy || controller.currentTrack == null) return;
    if (controller.isPlaying) {
      playerSelectionFeedback();
      await controller.pause();
    } else if (controller.canResume) {
      playerSelectionFeedback();
      await controller.resume();
    } else if (controller.queue.isNotEmpty) {
      playerSelectionFeedback();
      await controller.playQueue(
        controller.queue,
        initialIndex: controller.currentIndex ?? 0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final hasTrack = controller.currentTrack != null;
    final busy = controller.isBusy;
    final playing = controller.isPlaying;
    final enabled = hasTrack && !busy;
    final size = compact
        ? SoundifySizing.touchTarget
        : large
        ? SoundifySizing.playButton
        : SoundifySizing.primaryButtonHeight + SoundifySpacing.xxs;
    final secondaryStyle = IconButton.styleFrom(
      enableFeedback: false,
      minimumSize: const Size.square(SoundifySizing.touchTarget),
      fixedSize: const Size.square(SoundifySizing.touchTarget),
      padding: EdgeInsets.zero,
    );
    final iconSize = compact ? 28.0 : SoundifySizing.transportIcon;
    final primaryIconSize = compact
        ? 28.0
        : large
        ? 36.0
        : 32.0;

    final buttons = <Widget>[
      if (!compact)
        IconButton(
          key: const ValueKey('transport-previous'),
          tooltip: 'آهنگ قبلی',
          onPressed: enabled && controller.hasPrevious
              ? () => unawaited(skipPlayerTrack(controller, forward: false))
              : null,
          style: secondaryStyle,
          icon: Icon(Icons.skip_previous, size: iconSize),
        ),
      IconButton.filled(
        key: const ValueKey('transport-toggle'),
        tooltip: busy
            ? 'در حال آماده‌سازی موسیقی'
            : playing
            ? 'توقف موقت'
            : 'پخش',
        onPressed: enabled ? () => unawaited(_togglePlayback()) : null,
        style: IconButton.styleFrom(
          enableFeedback: false,
          minimumSize: Size.square(size),
          fixedSize: Size.square(size),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
        ),
        icon: busy
            ? reducedMotion
                  ? Icon(Icons.hourglass_empty_rounded, size: primaryIconSize)
                  : SizedBox.square(
                      dimension: compact ? 20 : 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onSurfaceVariant,
                      ),
                    )
            : Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: primaryIconSize,
              ),
      ),
      IconButton(
        key: const ValueKey('transport-next'),
        tooltip: 'آهنگ بعدی',
        onPressed: enabled && controller.hasNext
            ? () => unawaited(skipPlayerTrack(controller, forward: true))
            : null,
        style: secondaryStyle,
        icon: Icon(
          compact ? Icons.skip_next_rounded : Icons.skip_next,
          size: iconSize,
        ),
      ),
    ];

    // Transport remains LTR in both app directions. Wrap rather than shrink
    // touch targets if a very narrow window cannot hold all buttons.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: compact
            ? 0
            : large
            ? SoundifySpacing.md
            : SoundifySpacing.xs,
        runSpacing: SoundifySpacing.xs,
        children: buttons,
      ),
    );
  }
}
