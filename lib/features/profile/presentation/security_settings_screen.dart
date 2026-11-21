import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart';

class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState
    extends ConsumerState<SecuritySettingsScreen> {
  bool _busy = false;

  Future<void> _toggleBiometrics(bool enabled) async {
    if (_busy) return;

    setState(() => _busy = true);

    String message;

    try {
      final session = ref.read(sessionControllerProvider);

      if (enabled) {
        final success = await session.enableBiometrics();

        message = success
            ? 'ورود بیومتریک فعال شد'
            : 'بیومتریک در دسترس نیست یا تأیید نشد';
      } else {
        await session.disableBiometrics();

        message = 'ورود بیومتریک غیرفعال شد';
      }
    } catch (_) {
      message = 'خطایی در تنظیمات بیومتریک رخ داد';
    }

    if (!mounted) return;

    setState(() => _busy = false);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.read(sessionControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات امنیتی')),
      body: AnimatedBuilder(
        animation: session,
        builder: (context, child) {
          return ListView(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('ورود بیومتریک'),
                subtitle: const Text(
                  'استفاده از اثر انگشت یا تشخیص چهره '
                  'برای باز کردن برنامه',
                ),
                value: session.biometricsEnabled,
                onChanged: _busy
                    ? null
                    : (enabled) {
                        _toggleBiometrics(enabled);
                      },
              ),

              const Divider(),

              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'برای فعال‌سازی، باید یک بار '
                  'هویت خود را با حسگر دستگاه تأیید کنید. '
                  'بعد از فعال‌سازی، هنگام اجرای مجدد '
                  'Soundify از شما تأیید بیومتریک خواسته می‌شود.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
