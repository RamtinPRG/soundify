import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/sizing.dart';
import '../../../core/design_system/spacing.dart';
import '../../../core/design_system/text_formatters.dart';
import '../../../core/widgets/soundify_app_bar.dart';
import '../../../core/widgets/soundify_content_width.dart';
import '../../../core/widgets/soundify_section_header.dart';
import '../../../core/widgets/soundify_state_view.dart';
import '../../tracks/data/models/track.dart';
import '../../tracks/presentation/widgets/soundify_track_tile.dart';
import '../data/playback_controller.dart';
import 'widgets/artwork_backdrop.dart';
import 'widgets/now_playing_header.dart';
import 'widgets/playback_controls.dart';
import 'widgets/playback_equalizer.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(playbackControllerProvider);

    return Scaffold(
      appBar: SoundifyAppBar(context: context, title: 'در حال پخش'),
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
                  final current = toPersianDigits(
                    ((controller.currentIndex ?? 0) + 1).toString(),
                  );
                  final total = toPersianDigits(
                    controller.queue.length.toString(),
                  );
                  return CustomScrollView(
                    key: const PageStorageKey('now-playing-scroll'),
                    slivers: [
                      SliverToBoxAdapter(
                        child: _PlayerComposition(
                          track: track,
                          controller: controller,
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SoundifySpacing.md,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Divider(),
                              const SizedBox(height: SoundifySpacing.md),
                              SoundifySectionHeader(
                                title: 'صف پخش',
                                subtitle: '$current از $total',
                              ),
                              const SizedBox(height: SoundifySpacing.xs),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          SoundifySpacing.md,
                          0,
                          SoundifySpacing.md,
                          SoundifySpacing.lg,
                        ),
                        sliver: SliverList.builder(
                          itemCount: controller.queue.length,
                          itemBuilder: (context, index) {
                            return SoundifyTrackTile(
                              key: ValueKey('queue-item-$index'),
                              track: controller.queue[index],
                              selected: index == controller.currentIndex,
                              isPlaying: controller.isPlaying,
                              onTap: controller.isBusy
                                  ? null
                                  : () => unawaited(controller.jumpTo(index)),
                            );
                          },
                        ),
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
                child: NowPlayingArtwork(track: track),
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
