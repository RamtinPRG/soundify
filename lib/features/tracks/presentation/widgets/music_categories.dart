import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';

import '../../data/models/music_category.dart';
import 'music_category_card.dart';

class MusicCategories extends StatelessWidget {
  const MusicCategories({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SoundifySectionHeader(
          title: 'کشف موسیقی',
          subtitle: 'آهنگ‌ها را به روش دلخواهت پیدا کن',
        ),
        const SizedBox(height: SoundifySpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = SoundifySpacing.sm;
            final width = constraints.maxWidth;
            final fontSize = SoundifyTypography.title.fontSize!;
            final scale = math.max(
              1.0,
              MediaQuery.textScalerOf(context).scale(fontSize) / fontSize,
            );
            final minimum = SoundifySizing.categoryCardMinWidth * scale;
            final columns = ((width + gap) / (minimum + gap))
                .floor()
                .clamp(1, 4)
                .toInt();
            final itemWidth = (width - (columns - 1) * gap) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final category in MusicCategory.values)
                  SizedBox(
                    width: category == MusicCategory.all ? width : itemWidth,
                    child: MusicCategoryCard(
                      category: category,
                      horizontal: category == MusicCategory.all && width >= 240,
                      onTap: () => context.push('/catalog/${category.name}'),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
