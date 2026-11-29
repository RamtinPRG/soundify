import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';

/// Editorial introduction, with a single page-level heading.
class HomeIntro extends StatelessWidget {
  const HomeIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'موسیقی برای هر لحظه',
            style: SoundifyTypography.pageTitle.copyWith(
              color: colors.onSurface,
            ),
          ),
        ),
        const SizedBox(height: SoundifySpacing.xs),
        Text(
          'آهنگ‌های جدید و منتخب را کشف کنید',
          style: SoundifyTypography.body.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
