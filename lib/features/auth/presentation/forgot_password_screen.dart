import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  Timer? _timer;

  bool _codeRequested = false;
  bool _completed = false;
  bool _loading = false;
  bool _showPassword = false;

  int _secondsRemaining = 0;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ایمیل خود را وارد کنید';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'ایمیل معتبر وارد کنید';
    }

    return null;
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = seconds > 0 ? seconds : 0;
    });

    if (seconds <= 0) return;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        }
      });

      if (_secondsRemaining == 0) {
        timer.cancel();
      }
    });
  }

  // Allows recovery when the user already has a code
  // from a previous session.
  void _alreadyHaveCode() {
    if (!(_emailFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _codeRequested = true;
      _error = null;
    });
  }

  Future<void> _requestCode() async {
    if (_loading || _secondsRemaining > 0) return;

    if (!_codeRequested && !(_emailFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final seconds = await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: _emailController.text.trim());

      if (!mounted) return;

      setState(() {
        _codeRequested = true;
      });

      _startCountdown(seconds);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('کد بازیابی به ایمیل ارسال شد')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 429) {
        setState(() {
          _codeRequested = true;
          _error =
              'درخواست اخیر هنوز محدودیت زمانی دارد. '
              'اگر کد را دریافت کرده‌اید، آن را وارد کنید.';
        });

        _startCountdown(60);
      } else {
        setState(() {
          _error = error.statusCode == 404
              ? 'حساب فعال با این ایمیل پیدا نشد'
              : error.message;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'ارسال کد انجام نشد. دوباره تلاش کنید.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _confirmReset() async {
    if (!(_resetFormKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .confirmPasswordReset(
            email: _emailController.text.trim(),
            code: _codeController.text.trim(),
            newPassword: _passwordController.text,
          );

      if (!mounted) return;

      _timer?.cancel();

      setState(() {
        _completed = true;
        _secondsRemaining = 0;
      });
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.statusCode == 400
            ? 'کد نامعتبر یا منقضی شده است، '
                  'یا رمز عبور پذیرفته نشد'
            : error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'بازیابی رمز عبور انجام نشد';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _changeEmail() {
    _timer?.cancel();

    _codeController.clear();
    _passwordController.clear();
    _confirmController.clear();

    setState(() {
      _codeRequested = false;
      _secondsRemaining = 0;
      _error = null;
    });
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'ایمیل حساب کاربری خود را وارد کنید '
          'تا کد بازیابی برای شما ارسال شود.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        Form(
          key: _emailFormKey,
          child: TextFormField(
            controller: _emailController,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'ایمیل',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: _validateEmail,
          ),
        ),

        if (_error != null) _buildError(),

        const SizedBox(height: 24),

        FilledButton(
          onPressed: _loading ? null : _requestCode,
          child: _loading
              ? const CircularProgressIndicator()
              : const Text('ارسال کد بازیابی'),
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: _loading ? null : _alreadyHaveCode,
          child: const Text('قبلاً کد دریافت کرده‌ام'),
        ),
      ],
    );
  }

  Widget _buildResetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'کد ۶ رقمی ارسال‌شده به ایمیل زیر '
          'و رمز عبور جدید را وارد کنید.',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 8),

        SelectableText(
          _emailController.text.trim(),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        Form(
          key: _resetFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _codeController,
                enabled: !_loading,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'کد بازیابی',
                  hintText: '123456',
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (!RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')) {
                    return 'کد باید ۶ رقم باشد';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                enabled: !_loading,
                obscureText: !_showPassword,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: 'رمز عبور جدید',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _showPassword = !_showPassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 8) {
                    return 'رمز عبور باید حداقل ۸ کاراکتر باشد';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _confirmController,
                enabled: !_loading,
                obscureText: !_showPassword,
                decoration: const InputDecoration(
                  labelText: 'تکرار رمز عبور جدید',
                  prefixIcon: Icon(Icons.lock_reset),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value != _passwordController.text) {
                    return 'رمزهای عبور مطابقت ندارند';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),

        if (_error != null) _buildError(),

        const SizedBox(height: 24),

        FilledButton(
          onPressed: _loading ? null : _confirmReset,
          child: _loading
              ? const CircularProgressIndicator()
              : const Text('تغییر رمز عبور'),
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: _loading || _secondsRemaining > 0 ? null : _requestCode,
          child: Text(
            _secondsRemaining > 0
                ? 'ارسال مجدد تا $_secondsRemaining ثانیه'
                : 'ارسال مجدد کد',
          ),
        ),

        TextButton(
          onPressed: _loading ? null : _changeEmail,
          child: const Text('تغییر ایمیل'),
        ),
      ],
    );
  }

  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        _error!,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }

  Widget _buildCompletedStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),

        const SizedBox(height: 20),

        const Text(
          'رمز عبور شما با موفقیت تغییر کرد.',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('ورود به حساب کاربری'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بازیابی رمز عبور')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.lock_reset, size: 64),

                const SizedBox(height: 24),

                Text(
                  _completed ? 'رمز عبور تغییر کرد' : 'فراموشی رمز عبور',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                if (_completed)
                  _buildCompletedStep()
                else if (_codeRequested)
                  _buildResetStep()
                else
                  _buildEmailStep(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
