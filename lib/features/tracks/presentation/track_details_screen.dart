import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_busy_indicator.dart';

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48),
              const SizedBox(height: 16),
              const Text('اطلاعات آهنگ دریافت نشد'),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  ref.invalidate(trackDetailsProvider(id));
                },
                icon: const Icon(Icons.refresh),
                label: const Text('تلاش مجدد'),
              ),
            ],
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

              Text(
                track.title ?? 'بدون عنوان',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),

              const SizedBox(height: 8),

              Text(
                track.artist ?? 'هنرمند نامشخص',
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
                value: track.album ?? 'نامشخص',
              ),

              _DetailRow(
                icon: Icons.timer_outlined,
                label: 'مدت زمان',
                value: formatTrackDuration(track.durationSeconds),
              ),

              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 12),
          Text(label),
          const SizedBox(width: 16),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
