import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/config/app_version.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_logo.dart';

class SoundifyAboutDialog extends StatelessWidget {
  const SoundifyAboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('درباره Soundify'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SoundifyLogo(size: 72),
            const SizedBox(height: SoundifySpacing.md),
            const Text('نسخه انتشار', textAlign: TextAlign.center),
            const SelectableText(
              SoundifyVersion.release,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SoundifySpacing.md),
            Text(
              'موسیقی، همیشه همراه تو',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('بستن'),
        ),
      ],
    );
  }
}
