import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_metadata_text.dart';

import '../../data/models/track.dart';
import '../track_formatters.dart';
import 'track_artwork.dart';

/// A presentation-only track row. The caller owns navigation, playback and
/// contextual actions. The action is a sibling of the primary tap target.
class SoundifyTrackTile extends StatelessWidget {
  const SoundifyTrackTile({
    super.key,
    required this.track,
    this.onTap,
    this.action,
    this.showAlbum = false,
    this.subtitleMaxLines = 1,
    this.selected = false,
    this.isPlaying = false,
    this.horizontalPadding = SoundifySpacing.xs,
  }) : assert(subtitleMaxLines > 0),
       assert(horizontalPadding >= 0);

  final Track track;
  final VoidCallback? onTap;
  final Widget? action;
  final bool showAlbum;
  final int subtitleMaxLines;
  final bool selected;
  final bool isPlaying;
  final double horizontalPadding;

  String _nonEmpty(String? value, String fallback) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? fallback : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = _nonEmpty(track.title, 'بدون عنوان');
    final album = track.album?.trim();
    final subtitle = [
      _nonEmpty(track.artist, 'هنرمند نامشخص'),
      if (showAlbum && album != null && album.isNotEmpty) album,
    ].join(' • ');
    final radius = BorderRadius.circular(SoundifyShapes.md);

    final status = selected
        ? Icon(
            isPlaying ? Icons.equalizer : Icons.pause_circle_outline,
            color: colors.primary,
            size: SoundifySizing.icon,
            semanticLabel: isPlaying ? 'در حال پخش' : 'آهنگ فعلی',
          )
        : Text(
            formatTrackDuration(track.durationSeconds),
            textDirection: TextDirection.ltr,
            style: SoundifyTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          );

    return Material(
      color: selected
          ? colors.primaryContainer.withValues(alpha: 0.25)
          : Colors.transparent,
      borderRadius: radius,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              selected: selected,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: SoundifySizing.trackRowMinHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: SoundifySpacing.xs,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Reserve room for metadata when width is restricted or
                        // the duration text grows with the system text scaler.
                        final scale =
                            MediaQuery.textScalerOf(context).scale(12) / 12;
                        final stacked =
                            constraints.maxWidth <
                            260 + 72 * (scale - 1).clamp(0.0, double.infinity);
                        return Row(
                          children: [
                            TrackArtwork(
                              track: track,
                              size: SoundifySizing.trackArtwork,
                              borderRadius: SoundifyShapes.md,
                            ),
                            const SizedBox(width: SoundifySpacing.sm),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SoundifyMetadataText(
                                    title,
                                    style: SoundifyTypography.title.copyWith(
                                      color: selected
                                          ? colors.primary
                                          : colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: SoundifySpacing.xxs),
                                  SoundifyMetadataText(
                                    subtitle,
                                    maxLines: subtitleMaxLines,
                                    style: SoundifyTypography.bodySmall
                                        .copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                  if (stacked) ...[
                                    const SizedBox(height: SoundifySpacing.xxs),
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: status,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (!stacked) ...[
                              const SizedBox(width: SoundifySpacing.sm),
                              status,
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
