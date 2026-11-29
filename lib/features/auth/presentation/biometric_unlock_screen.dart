import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart';

class BiometricUnlockScreen extends ConsumerStatefulWidget {
  const BiometricUnlockScreen({super.key});

  @override
  ConsumerState<BiometricUnlockScreen> createState() =>
      _BiometricUnlockScreenState();
}

class _BiometricUnlockScreenState extends ConsumerState<BiometricUnlockScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _unlock() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final success = await ref
          .read(sessionControllerProvider)
          .unlockWithBiometrics();

      if (!success && mounted) {
        setState(() {
          _error = 'احراز هویت انجام نشد. دوباره تلاش کنید.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'احراز هویت بیومتریک در دسترس نیست.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _usePassword() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      await ref.read(sessionControllerProvider).usePasswordInstead();
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'امکان خروج از نشست وجود ندارد.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.fingerprint, size: 90),

                  const SizedBox(height: 24),

                  Text(
                    'ورود امن به Soundify',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'برای باز کردن برنامه از اثر انگشت '
                    'یا تشخیص چهره استفاده کنید.',
                    textAlign: TextAlign.center,
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),

                  FilledButton.icon(
                    onPressed: _loading ? null : _unlock,
                    icon: const Icon(Icons.lock_open),
                    label: Text(
                      _loading
                          ? 'در حال تأیید...'
                          : 'ورود با اثر انگشت یا چهره',
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: _loading ? null : _usePassword,
                    child: const Text('ورود با ایمیل و رمز عبور'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
