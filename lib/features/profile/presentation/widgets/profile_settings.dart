import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';

/// Account operations are provided by the parent; this widget only organizes them.
class ProfileSettings extends StatelessWidget {
  const ProfileSettings({
    super.key,
    required this.busy,
    required this.onSecurity,
    required this.onLogout,
    this.onPreferences,
    this.onAbout,
  });

  final bool busy;
  final VoidCallback onSecurity;
  final VoidCallback onLogout;
  final VoidCallback? onPreferences;
  final VoidCallback? onAbout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SoundifySectionHeader(title: 'تنظیمات'),
        const SizedBox(height: SoundifySpacing.xs),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.security_rounded),
                title: const Text('تنظیمات امنیتی'),
                subtitle: const Text('احراز هویت بیومتریک و امنیت دستگاه'),
                trailing: const SoundifyForwardChevron(),
                onTap: busy ? null : onSecurity,
              ),
              if (onPreferences != null) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune),
                  title: const Text('تنظیمات برنامه'),
                  subtitle: const Text('نمایش و دسترس‌پذیری'),
                  trailing: const SoundifyForwardChevron(),
                  onTap: busy ? null : onPreferences,
                ),
              ],
              if (onAbout != null) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('درباره برنامه'),
                  subtitle: const Text('اطلاعات نسخه برنامه'),
                  trailing: const SoundifyForwardChevron(),
                  onTap: busy ? null : onAbout,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: SoundifySpacing.md),
        Card(
          child: ListTile(
            leading: busy
                ? const Icon(Icons.hourglass_empty_rounded)
                : Icon(Icons.logout_rounded, color: colors.error),
            title: Text(
              'خروج از حساب کاربری',
              style: TextStyle(color: colors.error),
            ),
            enabled: !busy,
            onTap: busy ? null : onLogout,
          ),
        ),
      ],
    );
  }
}
