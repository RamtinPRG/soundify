import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_logo.dart';

class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SoundifySpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SoundifyLogo(size: 144, showTagline: true),
                const SizedBox(height: SoundifySpacing.xl),
                if (reduced)
                  Icon(Icons.hourglass_empty_rounded, color: colors.primary)
                else
                  SizedBox(
                    width: 96,
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(4),
                      backgroundColor: colors.outlineVariant,
                      color: colors.primary,
                      semanticsLabel: 'در حال آماده‌سازی',
                    ),
                  ),
                const SizedBox(height: SoundifySpacing.sm),
                Text(
                  'در حال آماده‌سازی',
                  style: SoundifyTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
