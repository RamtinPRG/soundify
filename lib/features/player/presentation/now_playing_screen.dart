import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/motion.dart';
import '../../../core/design_system/sizing.dart';
import '../../../core/design_system/spacing.dart';
import '../../../core/widgets/soundify_app_bar.dart';
import '../../../core/widgets/soundify_content_width.dart';
import '../../../core/widgets/soundify_state_view.dart';
import '../../tracks/data/models/track.dart';
import '../data/playback_controller.dart';
import 'widgets/artwork_backdrop.dart';
import 'widgets/now_playing_header.dart';
import 'widgets/playback_controls.dart';
import 'widgets/playback_equalizer.dart';
import 'widgets/playback_queue.dart';
import 'widgets/player_gestures.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  final _scrollController = ScrollController();
  final _queueHeaderKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showQueue() {
    final header = _queueHeaderKey.currentContext;
    if (header == null) return;
    unawaited(
      Scrollable.ensureVisible(
        header,
        duration: SoundifyMotion.durationOf(context, SoundifyMotion.emphasized),
        curve: SoundifyMotion.curve,
      ),
    );
  }

  void _showPlayer() {
    if (!_scrollController.hasClients) return;
    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.emphasized,
    );
    if (duration == Duration.zero) {
      _scrollController.jumpTo(0);
    } else {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: duration,
          curve: SoundifyMotion.curve,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(playbackControllerProvider);

    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'در حال پخش',
        actions: [
          ListenableBuilder(
            listenable: controller,
            builder: (context, child) => IconButton(
              tooltip: 'رفتن به صف پخش',
              onPressed: controller.currentTrack == null ? null : _showQueue,
              icon: const Icon(Icons.queue_music_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) => ArtworkBackdrop(
                  coverUrl: controller.currentTrack?.coverUrl,
                ),
              ),
            ),
            SoundifyContentWidth(
              maxWidth: SoundifySizing.playerContentMaxWidth,
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) {
                  final track = controller.currentTrack;
                  if (track == null) {
                    return const Center(
                      child: SingleChildScrollView(
                        child: SoundifyEmptyState(
                          title: 'هیچ آهنگی در حال پخش نیست',
                          description:
                              'برای شروع، یک آهنگ یا پلی‌لیست انتخاب کنید.',
                        ),
                      ),
                    );
                  }
                  return CustomScrollView(
                    key: const PageStorageKey('now-playing-scroll'),
                    controller: _scrollController,
                    slivers: [
                      SliverToBoxAdapter(
                        child: _PlayerComposition(
                          track: track,
                          controller: controller,
                        ),
                      ),
                      PlaybackQueue(
                        controller: controller,
                        headerKey: _queueHeaderKey,
                        onShowPlayer: _showPlayer,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerComposition extends StatelessWidget {
  const _PlayerComposition({required this.track, required this.controller});

  final Track track;
  final PlaybackController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = MediaQuery.sizeOf(context);
        final wide =
            constraints.maxWidth >= 560 && viewport.width > viewport.height;
        final padding =
            constraints.maxWidth >= SoundifySizing.wideLayoutBreakpoint
            ? SoundifySpacing.lg
            : SoundifySpacing.md;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            padding,
            SoundifySpacing.lg,
            padding,
            SoundifySpacing.md,
          ),
          child: Flex(
            key: const ValueKey('now-playing-composition'),
            direction: wide ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                flex: wide ? 1 : 0,
                child: PlayerSwipeRegion(
                  key: const ValueKey('now-playing-swipe'),
                  axis: Axis.horizontal,
                  interactionToken: (
                    controller.currentTrackId,
                    controller.currentIndex,
                    controller.isBusy,
                    controller.queue,
                  ),
                  // Match the LTR transport controls, regardless of locale.
                  onSwipe: (travel) => unawaited(
                    skipPlayerTrack(controller, forward: travel < 0),
                  ),
                  child: NowPlayingArtwork(track: track),
                ),
              ),
              SizedBox(
                width: wide ? SoundifySpacing.lg : 0,
                height: wide ? 0 : SoundifySpacing.lg,
              ),
              Flexible(
                flex: wide ? 1 : 0,
                child: _PlayerPanel(track: track, controller: controller),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel({required this.track, required this.controller});

  final Track track;
  final PlaybackController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NowPlayingMetadata(track: track),
          const SizedBox(height: SoundifySpacing.md),
          PlaybackEqualizer(
            key: ValueKey(controller.currentTrackId),
            active:
                controller.isPlaying &&
                !controller.isBusy &&
                !controller.isBuffering &&
                !controller.isCompleted,
          ),
          const SizedBox(height: SoundifySpacing.xs),
          PlaybackControls(
            controller: controller,
            large: constraints.maxWidth >= 280,
          ),
        ],
      ),
    );
  }
}
