import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/music_category.dart';

class MusicCategories extends StatelessWidget {
  const MusicCategories({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'کشف موسیقی',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'آهنگ‌ها را به روش دلخواهت پیدا کن',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 16),

        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;

            // Leave enough room for labels when system text size increases.
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final minCardWidth = 134.0 * textScale.clamp(1.0, 2.0);
            final columns = constraints.maxWidth < 2 * minCardWidth + gap
                ? 1
                : 2;

            final itemWidth = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - gap) / 2;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final category in MusicCategory.values)
                  SizedBox(
                    width: category == MusicCategory.all
                        ? constraints.maxWidth
                        : itemWidth,
                    child: _CategoryCard(category: category),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final MusicCategory category;

  IconData get _icon => switch (category) {
    MusicCategory.featured => Icons.star_rounded,

    MusicCategory.latest => Icons.auto_awesome_rounded,

    MusicCategory.shortest => Icons.timer_outlined,

    MusicCategory.longest => Icons.schedule_rounded,

    MusicCategory.all => Icons.library_music_rounded,
  };

  Color get _background => switch (category) {
    MusicCategory.featured => const Color(0xFF503C7C),

    MusicCategory.latest => const Color(0xFF245F58),

    MusicCategory.shortest => const Color(0xFF795035),

    MusicCategory.longest => const Color(0xFF344F76),

    MusicCategory.all => const Color(0xFF59415D),
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        key: ValueKey('category-${category.name}'),

        onTap: () {
          context.push('/catalog/${category.name}');
        },

        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(_icon, color: Colors.white, size: 30),

                  const Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Text(
                category.shortTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
