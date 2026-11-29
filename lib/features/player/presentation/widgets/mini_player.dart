import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../../tracks/data/models/track.dart';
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
        if (track == null) return const SizedBox.shrink();

        final content = _MiniPlayerBar(
          track: track,
          controller: controller,
          onOpen: () => context.push('/now-playing'),
          onToggle: () => unawaited(_togglePlayback(controller)),
          onNext: () => unawaited(controller.next()),
        );
        return respectBottomInset
            ? SafeArea(top: false, child: content)
            : content;
      },
    );
  }
}

/// Presentation only. Playback and routing remain owned by MiniPlayer.
class _MiniPlayerBar extends StatelessWidget {
  const _MiniPlayerBar({
    required this.track,
    required this.controller,
    required this.onOpen,
    required this.onToggle,
    required this.onNext,
  });

  final Track track;
  final PlaybackController controller;
  final VoidCallback onOpen;
  final VoidCallback onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final busy = controller.isBusy;
    final waiting = busy || controller.isBuffering;
    final durationMs = controller.duration?.inMilliseconds ?? 0;
    final progress = durationMs > 0
        ? (controller.position.inMilliseconds / durationMs)
              .clamp(0.0, 1.0)
              .toDouble()
        : 0.0;
    final error = controller.errorMessage;
    final status =
        error ??
        (busy
            ? 'در حال آماده‌سازی موسیقی'
            : controller.isBuffering
            ? 'در حال بارگذاری موسیقی'
            : null);

    final metadata = _MiniPlayerMetadata(
      track: track,
      status: status,
      hasError: error != null,
      onOpen: onOpen,
    );
    final controls = Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filled(
            tooltip: busy
                ? 'در حال آماده‌سازی موسیقی'
                : controller.isPlaying
                ? 'توقف موقت'
                : 'پخش',
            onPressed: busy ? null : onToggle,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(SoundifySizing.touchTarget),
              padding: EdgeInsets.zero,
            ),
            icon: busy
                ? reducedMotion
                      ? const Icon(Icons.hourglass_empty_rounded)
                      : SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.onSurfaceVariant,
                          ),
                        )
                : Icon(
                    controller.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 28,
                  ),
          ),
          IconButton(
            tooltip: 'آهنگ بعدی',
            onPressed: !busy && controller.hasNext ? onNext : null,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(SoundifySizing.touchTarget),
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(Icons.skip_next_rounded, size: 28),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SoundifySpacing.xs,
        vertical: SoundifySpacing.xxs,
      ),
      child: Material(
        key: const ValueKey('mini-player'),
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SoundifyShapes.lg),
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(SoundifySpacing.xs),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight:
                      SoundifySizing.miniPlayerHeight -
                      2 * SoundifySpacing.xs -
                      SoundifySizing.progressHeight,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Keep both controls available even in unusually narrow
                    // windows. No fixed height or forced text scale.
                    if (constraints.maxWidth < 240) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          metadata,
                          const SizedBox(height: SoundifySpacing.xxs),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: controls,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: metadata),
                        const SizedBox(width: SoundifySpacing.xxs),
                        controls,
                      ],
                    );
                  },
                ),
              ),
            ),
            // Passive progress, never a seek target. Preserve LTR playback
            // direction independently of the surrounding RTL layout.
            Directionality(
              textDirection: TextDirection.ltr,
              child: LinearProgressIndicator(
                value: waiting && !reducedMotion ? null : progress,
                minHeight: SoundifySizing.progressHeight,
                backgroundColor: colors.surfaceContainerHighest,
                color: colors.primary,
                semanticsLabel: waiting
                    ? 'در حال بارگذاری موسیقی'
                    : 'پیشرفت پخش',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniPlayerMetadata extends StatelessWidget {
  const _MiniPlayerMetadata({
    required this.track,
    required this.status,
    required this.hasError,
    required this.onOpen,
  });

  final Track track;
  final String? status;
  final bool hasError;
  final VoidCallback onOpen;

  String _nonEmpty(String? value, String fallback) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? fallback : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'باز کردن صفحه پخش',
      child: InkWell(
        key: const ValueKey('mini-player-open'),
        borderRadius: BorderRadius.circular(SoundifyShapes.md),
        onTap: onOpen,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SoundifySizing.touchTarget,
          ),
          child: Row(
            children: [
              TrackArtwork(
                track: track,
                size: SoundifySizing.miniPlayerArtwork,
                borderRadius: SoundifyShapes.sm,
              ),
              const SizedBox(width: SoundifySpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SoundifyMetadataText(
                      _nonEmpty(track.title, 'بدون عنوان'),
                      style: SoundifyTypography.title.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: SoundifySpacing.xxs),
                    Semantics(
                      liveRegion: status != null,
                      child: SoundifyMetadataText(
                        status ?? _nonEmpty(track.artist, 'هنرمند نامشخص'),
                        style: SoundifyTypography.bodySmall.copyWith(
                          color: hasError
                              ? colors.error
                              : status != null
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
