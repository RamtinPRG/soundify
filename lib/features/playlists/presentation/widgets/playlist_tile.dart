import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../data/models/playlist.dart';
import 'playlist_artwork.dart';

class PlaylistTile extends StatelessWidget {
  const PlaylistTile({super.key, required this.playlist, required this.onTap});

  final Playlist playlist;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final count = playlist.trackCount;
    final countText = count == null
        ? 'تعداد آهنگ نامشخص'
        : '${Directionality.of(context) == TextDirection.rtl ? toPersianDigits(count.toString()) : count} آهنگ';
    final description = playlist.description?.trim();
    final visibility = playlist.isPublic;
    return Material(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(SoundifyShapes.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(SoundifyShapes.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(SoundifySpacing.sm),
          child: Row(
            children: [
              PlaylistArtwork(
                playlistId: playlist.id,
                size: SoundifySizing.playlistArtwork,
              ),
              const SizedBox(width: SoundifySpacing.sm),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SoundifyMetadataText(
                      playlist.name,
                      maxLines: 2,
                      style: SoundifyTypography.title,
                    ),
                    const SizedBox(height: SoundifySpacing.xxs),
                    SoundifyMetadataText(
                      countText,
                      style: SoundifyTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (description != null && description.isNotEmpty)
                      SoundifyMetadataText(
                        description,
                        maxLines: 2,
                        style: SoundifyTypography.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    if (visibility != null)
                      Text(
                        visibility ? 'عمومی' : 'خصوصی',
                        style: SoundifyTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: SoundifySpacing.xs),
              const SoundifyForwardChevron(),
            ],
          ),
        ),
      ),
    );
  }
}
