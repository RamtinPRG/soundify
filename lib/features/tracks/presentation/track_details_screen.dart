import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../data/models/track.dart';
import '../providers/tracks_providers.dart';
import '../../favorites/presentation/widgets/favorite_button.dart';
import 'track_formatters.dart';
import 'widgets/track_artwork.dart';
import '../../playlists/presentation/widgets/add_to_playlist_sheet.dart';
import '../../player/presentation/widgets/track_play_button.dart';
import '../../player/presentation/widgets/mini_player.dart';

class TrackDetailsScreen extends ConsumerWidget {
  const TrackDetailsScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final details = ref.watch(trackDetailsProvider(id));

    return Scaffold(
      appBar: SoundifyAppBar(context: context, title: 'جزئیات آهنگ'),
      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),
      body: details.when(
        loading: () => const _TrackDetailsLoading(),
        error: (error, stackTrace) => Center(
          child: SingleChildScrollView(
            child: SoundifyErrorState(
              title: 'اطلاعات آهنگ دریافت نشد',
              onRetry: () => ref.invalidate(trackDetailsProvider(id)),
            ),
          ),
        ),
        data: (track) => _TrackDetailsContent(track: track),
      ),
    );
  }
}

// Keep this separate from the fullscreen player: this route describes a
// selected song, regardless of which song is currently playing.
class _TrackDetailsContent extends StatelessWidget {
  const _TrackDetailsContent({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _TrackDetailsBody(
      children: [
        DecoratedBox(
          key: const ValueKey('track-detail-hero'),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colors.primaryContainer.withValues(alpha: 0.45),
                colors.surfaceContainer,
              ],
            ),
            borderRadius: BorderRadius.circular(SoundifyShapes.xl),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(SoundifySpacing.md),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 600;
                final artwork = Center(
                  child: TrackArtwork(
                    track: track,
                    size: SoundifyLayout.artworkSize(
                      availableWidth: wide
                          ? constraints.maxWidth * 0.42
                          : constraints.maxWidth,
                      maximum: 256,
                      viewportHeight: MediaQuery.sizeOf(context).height,
                    ),
                    borderRadius: SoundifyShapes.lg,
                  ),
                );
                final panel = _TrackIdentityAndActions(track: track);
                return wide
                    ? Row(
                        children: [
                          artwork,
                          const SizedBox(width: SoundifySpacing.lg),
                          Expanded(child: panel),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          artwork,
                          const SizedBox(height: SoundifySpacing.lg),
                          panel,
                        ],
                      );
              },
            ),
          ),
        ),
        const SizedBox(height: SoundifySpacing.lg),
        const SoundifySectionHeader(title: 'اطلاعات آهنگ'),
        const SizedBox(height: SoundifySpacing.sm),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SoundifySpacing.md),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.album_outlined,
                  label: 'آلبوم',
                  value: _detailValue(track.album, 'نامشخص'),
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.timer_outlined,
                  label: 'مدت زمان',
                  value: formatTrackDuration(track.durationSeconds),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TrackIdentityAndActions extends StatelessWidget {
  const _TrackIdentityAndActions({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoundifyMetadataText(
          _detailValue(track.title, 'بدون عنوان'),
          maxLines: null,
          overflow: TextOverflow.visible,
          textAlign: TextAlign.center,
          style: SoundifyTypography.headline,
        ),
        const SizedBox(height: SoundifySpacing.xxs),
        SoundifyMetadataText(
          _detailValue(track.artist, 'هنرمند نامشخص'),
          maxLines: null,
          overflow: TextOverflow.visible,
          textAlign: TextAlign.center,
          style: SoundifyTypography.bodyLarge.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: SoundifySpacing.lg),
        TrackPlayButton(track: track),
        const SizedBox(height: SoundifySpacing.sm),
        Wrap(
          key: const ValueKey('track-detail-actions'),
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SoundifySpacing.sm,
          runSpacing: SoundifySpacing.xs,
          children: [
            FavoriteButton(key: ValueKey(track.id), track: track),
            AddToPlaylistButton(trackId: track.id),
          ],
        ),
      ],
    );
  }
}

class _TrackDetailsBody extends StatelessWidget {
  const _TrackDetailsBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 768),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SoundifySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class _TrackDetailsLoading extends StatelessWidget {
  const _TrackDetailsLoading();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: 'در حال دریافت اطلاعات آهنگ',
    child: ExcludeSemantics(
      child: _TrackDetailsBody(
        children: [
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = SoundifyLayout.artworkSize(
                  availableWidth: constraints.maxWidth,
                  maximum: 256,
                  viewportHeight: MediaQuery.sizeOf(context).height,
                );
                return SoundifySkeleton(
                  width: size,
                  height: size,
                  radius: SoundifyShapes.lg,
                );
              },
            ),
          ),
          const SizedBox(height: SoundifySpacing.lg),
          const Center(child: SoundifySkeleton(width: 180, height: 24)),
          const SizedBox(height: SoundifySpacing.xs),
          const Center(child: SoundifySkeleton(width: 116, height: 16)),
          const SizedBox(height: SoundifySpacing.lg),
          const SoundifySkeleton(height: SoundifySizing.primaryButtonHeight),
          const SizedBox(height: SoundifySpacing.lg),
          const SoundifySkeleton(height: 120),
        ],
      ),
    ),
  );
}

String _detailValue(String? value, String fallback) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? fallback : trimmed;
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.textDirection,
  });

  final IconData icon;
  final String label;
  final String value;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final valueText = SoundifyMetadataText(
      value,
      maxLines: null,
      overflow: TextOverflow.visible,
      textAlign: TextAlign.end,
      textDirection: textDirection,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final largeText = MediaQuery.textScalerOf(context).scale(14) >= 21;
          final stacked = constraints.maxWidth < 280 || largeText;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(width: 12),
              Expanded(
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(label),
                          const SizedBox(height: 4),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: valueText,
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(child: Text(label)),
                          const SizedBox(width: 16),
                          Expanded(child: valueText),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
