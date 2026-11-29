import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_app_bar.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/security/device_security_service.dart';
import '../../player/presentation/widgets/mini_player.dart';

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

  Widget _buildStatusTile({
    required String title,
    required bool? detected,
    required String detectedMessage,
    required String normalMessage,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    final IconData icon;
    final String message;
    final Color color;

    if (detected == null) {
      icon = Icons.help_outline;
      message = 'وضعیت نامشخص';
      color = colorScheme.onSurfaceVariant;
    } else if (detected) {
      icon = Icons.warning_amber_rounded;
      message = detectedMessage;
      color = colorScheme.error;
    } else {
      icon = Icons.check_circle_outline;
      message = normalMessage;
      color = colorScheme.primary;
    }

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(message),
    );
  }

  Widget _buildSecurityReport(AsyncValue<DeviceSecurityReport> report) {
    return report.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => const ListTile(
        leading: Icon(Icons.error_outline),
        title: Text('خطا در بررسی امنیت دستگاه'),
        subtitle: Text('لطفاً دوباره تلاش کنید.'),
      ),
      data: (result) => Column(
        children: [
          _buildStatusTile(
            title: 'دسترسی روت',
            detected: result.rootDetected,
            detectedMessage: 'نشانه‌هایی از دسترسی روت شناسایی شد',
            normalMessage: 'نشانه‌ای از دسترسی روت شناسایی نشد',
          ),

          _buildStatusTile(
            title: 'اجرای برنامه در شبیه‌ساز',
            detected: result.emulatorDetected,
            detectedMessage: 'احتمالاً برنامه در شبیه‌ساز اجرا می‌شود',
            normalMessage: 'دستگاه فیزیکی تشخیص داده شد',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.read(sessionControllerProvider);
    final securityReport = ref.watch(deviceSecurityReportProvider);

    return Scaffold(
      appBar: SoundifyAppBar(context: context, title: 'تنظیمات امنیتی'),
      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),
      body: AnimatedBuilder(
        animation: session,
        builder: (context, child) {
          return ListView(
            children: [
              // Biometric authentication
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('ورود بیومتریک'),
                subtitle: const Text('استفاده از اثر انگشت یا تشخیص چهره'),
                value: session.biometricsEnabled,
                onChanged: _busy ? null : _toggleBiometrics,
              ),

              const Divider(),

              // Device security heading
              ListTile(
                title: const Text(
                  'وضعیت امنیت دستگاه',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('بررسی دسترسی روت و شبیه‌ساز اندروید'),
                trailing: IconButton(
                  tooltip: 'بررسی مجدد',
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    ref.invalidate(deviceSecurityReportProvider);
                  },
                ),
              ),

              // Security results
              _buildSecurityReport(securityReport),

              const Divider(),

              // Informational note
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'نتایج این بررسی قطعی نیستند و صرفاً '
                  'برای آگاهی از وضعیت دستگاه نمایش '
                  'داده می‌شوند. شناسایی نشدن روت به '
                  'معنای تضمین امنیت کامل دستگاه نیست.',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
