import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';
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
        loading: () => const Center(
          child: SoundifyBusyIndicator(label: 'در حال دریافت اطلاعات آهنگ'),
        ),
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

class _TrackDetailsContent extends StatelessWidget {
  const _TrackDetailsContent({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: SoundifySizing.detailContentMaxWidth,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: LayoutBuilder(
                  builder: (context, constraints) => TrackArtwork(
                    track: track,
                    size: SoundifyLayout.artworkSize(
                      availableWidth: constraints.maxWidth,
                      maximum: SoundifySizing.detailArtworkMax,
                    ),
                    borderRadius: 20,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              SoundifyMetadataText(
                _detailValue(track.title, 'بدون عنوان'),
                maxLines: null,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 8),

              SoundifyMetadataText(
                _detailValue(track.artist, 'هنرمند نامشخص'),
                maxLines: null,
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 16),

              Center(
                child: FavoriteButton(key: ValueKey(track.id), track: track),
              ),

              const SizedBox(height: 12),

              Center(child: AddToPlaylistButton(trackId: track.id)),

              const SizedBox(height: 24),

              Center(child: TrackPlayButton(track: track)),

              const SizedBox(height: 32),

              const Divider(),

              _DetailRow(
                icon: Icons.album_outlined,
                label: 'آلبوم',
                value: _detailValue(track.album, 'نامشخص'),
              ),

              _DetailRow(
                icon: Icons.timer_outlined,
                label: 'مدت زمان',
                value: formatTrackDuration(track.durationSeconds),
                textDirection: TextDirection.ltr,
              ),

              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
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
