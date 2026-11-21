import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required this.email,
    this.initialCodeSent = false,
  });

  final String email;
  final bool initialCodeSent;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  Timer? _timer;
  int _secondsRemaining = 0;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();

    if (widget.initialCodeSent) {
      _startCountdown(60);
    }
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    _secondsRemaining = seconds;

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

  Future<void> _verify() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .verifyOtp(email: widget.email, code: _codeController.text.trim());

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('حساب کاربری شما تأیید شد')));

      context.go('/login');
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.statusCode == 400
            ? 'کد واردشده نامعتبر یا منقضی شده است'
            : error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'خطایی رخ داد. دوباره تلاش کنید.';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _resend() async {
    if (_loading || _secondsRemaining > 0) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final seconds = await ref
          .read(authRepositoryProvider)
          .requestVerificationOtp(email: widget.email);

      if (!mounted) return;

      setState(() {
        _startCountdown(seconds);
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('کد جدید ارسال شد')));
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        if (error.statusCode == 429) {
          _error = 'برای ارسال مجدد کد کمی صبر کنید';
          _startCountdown(60);
        } else {
          _error = error.message;
        }
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'ارسال مجدد کد انجام نشد';
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تأیید ایمیل')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.mark_email_read_outlined, size: 72),

                  const SizedBox(height: 24),

                  Text(
                    'تأیید حساب کاربری',
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    widget.initialCodeSent
                        ? 'کد ۶ رقمی ارسال‌شده به ایمیل خود را وارد کنید.'
                        : 'برای دریافت کد تأیید ایمیل، دکمه ارسال کد را بزنید.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  SelectableText(widget.email, textAlign: TextAlign.center),

                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _codeController,
                    enabled: !_loading,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'کد تأیید',
                      hintText: '123456',
                      border: OutlineInputBorder(),
                      counterText: '',
                    ),
                    validator: (value) {
                      if (value == null ||
                          !RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                        return 'کد باید ۶ رقم باشد';
                      }
                      return null;
                    },
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  FilledButton(
                    onPressed: _loading ? null : _verify,
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('تأیید کد'),
                  ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: _loading || _secondsRemaining > 0
                        ? null
                        : _resend,

                    child: Text(
                      _secondsRemaining > 0
                          ? 'ارسال مجدد تا $_secondsRemaining ثانیه'
                          : widget.initialCodeSent
                          ? 'ارسال مجدد کد'
                          : 'دریافت کد تأیید',
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: _loading ? null : () => context.go('/login'),
                    child: const Text('بازگشت به ورود'),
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
