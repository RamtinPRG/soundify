import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../data/models/playlist_detail.dart';
import 'playlist_artwork.dart';

class PlaylistHeader extends StatelessWidget {
  const PlaylistHeader({super.key, required this.detail});

  final PlaylistDetail detail;

  @override
  Widget build(BuildContext context) {
    final playlist = detail.playlist;
    final colors = Theme.of(context).colorScheme;
    final description = playlist.description?.trim();
    final metadata = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: SoundifyMetadataText(
            playlist.name,
            maxLines: 3,
            style: SoundifyTypography.pageTitle,
          ),
        ),
        if (description != null && description.isNotEmpty) ...[
          const SizedBox(height: SoundifySpacing.xs),
          SoundifyMetadataText(
            description,
            maxLines: null,
            style: SoundifyTypography.body,
          ),
        ],
        const SizedBox(height: SoundifySpacing.xs),
        Text(
          '${toPersianDigits((playlist.trackCount ?? detail.tracks.length).toString())} آهنگ',
          style: SoundifyTypography.bodySmall.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        if (playlist.isPublic != null)
          Text(
            playlist.isPublic! ? 'عمومی' : 'خصوصی',
            style: SoundifyTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final artwork = PlaylistArtwork(
          playlistId: playlist.id,
          size: constraints.maxWidth >= 480 ? 144 : 96,
        );
        if (constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(16) > 24) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: artwork),
              const SizedBox(height: SoundifySpacing.md),
              metadata,
            ],
          );
        }
        return Row(
          children: [
            artwork,
            const SizedBox(width: SoundifySpacing.md),
            Expanded(child: metadata),
          ],
        );
      },
    );
  }
}
