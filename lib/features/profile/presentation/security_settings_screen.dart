import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

import 'widgets/security_status_tile.dart';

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

  Widget _buildSecurityReport(AsyncValue<DeviceSecurityReport> report) {
    return report.when(
      skipLoadingOnRefresh: false,
      loading: () => const Padding(
        padding: EdgeInsets.all(SoundifySpacing.md),
        child: Column(
          children: [
            SoundifySkeleton(height: 56),
            SizedBox(height: SoundifySpacing.sm),
            SoundifySkeleton(height: 56),
          ],
        ),
      ),
      error: (error, stackTrace) => SoundifyErrorState(
        title: 'خطا در بررسی امنیت دستگاه',
        onRetry: () => ref.invalidate(deviceSecurityReportProvider),
      ),
      data: (result) => Column(
        children: [
          SecurityStatusTile(
            title: 'دسترسی روت',
            detected: result.rootDetected,
            detectedMessage: 'نشانه‌هایی از دسترسی روت شناسایی شد',
            normalMessage: 'نشانه‌ای از دسترسی روت شناسایی نشد',
          ),

          SecurityStatusTile(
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
      body: SafeArea(
        bottom: false,
        child: SoundifyContentWidth(
          maxWidth: SoundifySizing.detailContentMaxWidth,
          child: AnimatedBuilder(
            animation: session,
            builder: (context, child) => ListView(
              padding: const EdgeInsets.all(SoundifySpacing.md),
              children: [
                const SoundifySectionHeader(title: 'ورود و احراز هویت'),
                const SizedBox(height: SoundifySpacing.sm),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.fingerprint),
                        title: const Text('ورود بیومتریک'),
                        subtitle: const Text(
                          'استفاده از اثر انگشت یا تشخیص چهره',
                        ),
                        value: session.biometricsEnabled,
                        onChanged:
                            _busy ||
                                session.status != SessionStatus.authenticated
                            ? null
                            : _toggleBiometrics,
                      ),
                      if (_busy)
                        Semantics(
                          liveRegion: true,
                          child: const Padding(
                            padding: EdgeInsets.all(SoundifySpacing.sm),
                            child: Text('در حال تغییر تنظیمات بیومتریک'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: SoundifySpacing.lg),
                const SoundifySectionHeader(title: 'وضعیت امنیت دستگاه'),
                const SizedBox(height: SoundifySpacing.sm),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text(
                          'بررسی دسترسی روت و شبیه‌ساز اندروید',
                        ),
                        trailing: IconButton(
                          tooltip: 'بررسی مجدد',
                          icon: const Icon(Icons.refresh),
                          onPressed: securityReport.isLoading
                              ? null
                              : () => ref.invalidate(
                                  deviceSecurityReportProvider,
                                ),
                        ),
                      ),
                      const Divider(height: 1),
                      _buildSecurityReport(securityReport),
                    ],
                  ),
                ),
                const SizedBox(height: SoundifySpacing.md),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(SoundifySpacing.md),
                    child: Text(
                      'نتایج این بررسی قطعی نیستند و صرفاً '
                      'برای آگاهی از وضعیت دستگاه نمایش '
                      'داده می‌شوند. شناسایی نشدن روت به '
                      'معنای تضمین امنیت کامل دستگاه نیست.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
