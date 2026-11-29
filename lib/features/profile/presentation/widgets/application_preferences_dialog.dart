import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/preferences/application_preferences.dart';

class ApplicationPreferencesDialog extends ConsumerWidget {
  const ApplicationPreferencesDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(applicationPreferencesProvider);
    return AlertDialog(
      title: const Text('تنظیمات برنامه'),
      content: ListenableBuilder(
        listenable: preferences,
        builder: (context, child) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.motion_photos_off_outlined),
                title: const Text('کاهش حرکت'),
                subtitle: const Text('کاهش حرکت و انیمیشن‌های رابط کاربری'),
                value: preferences.reducedMotion,
                onChanged: !preferences.ready || preferences.busy
                    ? null
                    : preferences.setReducedMotion,
              ),
              const Text(
                'در صورت فعال بودن کاهش حرکت دستگاه، تنظیم سیستم همیشه رعایت می‌شود.',
              ),
              const SizedBox(height: 12),
              const Text(
                'این تنظیم روی همین دستگاه ذخیره می‌شود و به حساب کاربری وابسته نیست.',
              ),
              if (preferences.busy)
                Semantics(
                  liveRegion: true,
                  child: const Text('در حال بارگذاری یا ذخیره تنظیمات'),
                ),
              if (preferences.failed) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'دسترسی به تنظیمات انجام نشد. دوباره تلاش کنید.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                if (!preferences.ready)
                  TextButton(
                    onPressed: preferences.restore,
                    child: const Text('تلاش مجدد'),
                  ),
              ],
            ],
          ),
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
