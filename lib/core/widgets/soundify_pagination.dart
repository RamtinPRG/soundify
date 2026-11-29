import 'package:material_ui/material_ui.dart';

import '../design_system/spacing.dart';
import '../design_system/text_formatters.dart';

/// Stateless pagination; repositories/providers still own page state.
class SoundifyPagination extends StatelessWidget {
  const SoundifyPagination({
    super.key,
    required this.page,
    this.onPrevious,
    this.onNext,
  }) : assert(page >= 1);

  final int page;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: SoundifySpacing.sm,
    runSpacing: SoundifySpacing.xs,
    children: [
      OutlinedButton(
        onPressed: page == 1 ? null : onPrevious,
        child: const Text('صفحه قبل'),
      ),
      Text('صفحه ${toPersianDigits(page.toString())}'),
      FilledButton(onPressed: onNext, child: const Text('صفحه بعد')),
    ],
  );
}
