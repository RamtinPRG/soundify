import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import '../../../tracks/data/models/music_category.dart';
import '../../../tracks/data/models/paginated_tracks.dart';

/// Shared composition for the independent Home catalog requests. This widget
/// renders provider state but does not initiate requests or perform navigation.
class HomeCatalogSection extends StatelessWidget {
  const HomeCatalogSection({
    super.key,
    required this.category,
    required this.result,
    required this.loading,
    required this.emptyMessage,
    required this.onBrowse,
    required this.onRetry,
    required this.dataBuilder,
  });

  final MusicCategory category;
  final AsyncValue<PaginatedTracks> result;
  final Widget loading;
  final String emptyMessage;
  final VoidCallback onBrowse;
  final VoidCallback onRetry;
  final Widget Function(PaginatedTracks) dataBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoundifySectionHeader(
          title: category.title,
          actionLabel: 'مشاهده همه',
          onAction: onBrowse,
        ),
        const SizedBox(height: SoundifySpacing.sm),
        result.when(
          loading: () => loading,
          error: (error, stackTrace) => SoundifyErrorState(
            title: 'دریافت آهنگ‌ها با مشکل مواجه شد',
            onRetry: onRetry,
          ),
          data: (page) => page.results.isEmpty
              ? SoundifyEmptyState(title: emptyMessage)
              : dataBuilder(page),
        ),
      ],
    );
  }
}
