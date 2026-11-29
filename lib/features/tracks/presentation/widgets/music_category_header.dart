import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/shapes.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';

import '../../data/models/music_category.dart';
import 'music_category_appearance.dart';

/// Collection identity stays visible during loading, errors and empty pages.
/// Only display a total when the server supplies one.
class MusicCategoryHeader extends StatelessWidget {
  const MusicCategoryHeader({
    super.key,
    required this.category,
    required this.page,
    this.totalCount,
  });

  final MusicCategory category;
  final int page;
  final int? totalCount;

  @override
  Widget build(BuildContext context) {
    final appearance = musicCategoryAppearance(category);
    final (heading, description) = switch (category) {
      MusicCategory.featured => (
        'انتخاب‌های ویژه',
        'مجموعه آهنگ‌های منتخب سرویس',
      ),
      MusicCategory.latest => (
        'تازه‌های موسیقی',
        'به ترتیب زمان اضافه شدن به سرویس',
      ),
      MusicCategory.shortest => (
        'لحظه‌های کوتاه',
        'از آهنگ‌های کوتاه‌تر به طولانی‌تر',
      ),
      MusicCategory.longest => (
        'شنیدن طولانی‌تر',
        'از آهنگ‌های طولانی‌تر به کوتاه‌تر',
      ),
      MusicCategory.all => ('فهرست کامل', 'همه آهنگ‌ها به ترتیب عنوان'),
    };
    final count = totalCount;
    final detail = count != null && count >= 0
        ? '${toPersianDigits(count.toString())} آهنگ در این مجموعه'
        : 'صفحه جاری: ${toPersianDigits(page.toString())}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: appearance.background,
        borderRadius: BorderRadius.circular(SoundifyShapes.lg),
        border: Border.all(color: appearance.accent.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SoundifySpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: appearance.accent.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(SoundifyShapes.md),
                    ),
                    child: Icon(
                      appearance.icon,
                      color: appearance.accent,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: SoundifySpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      heading,
                      style: SoundifyTypography.headline.copyWith(
                        color: SoundifyColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SoundifySpacing.sm),
            Text(
              description,
              style: SoundifyTypography.body.copyWith(
                color: SoundifyColors.textPrimary,
              ),
            ),
            const SizedBox(height: SoundifySpacing.xs),
            Text(
              detail,
              key: const ValueKey('category-collection-info'),
              style: SoundifyTypography.bodySmall.copyWith(
                color: appearance.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
