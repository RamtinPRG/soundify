import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_auth_header.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_repository.dart';
import '../../../core/auth/session_controller.dart';

class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({super.key, required this.isRegister});

  final bool isRegister;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _getErrorMessage(ApiException error) {
    switch (error.statusCode) {
      case 400:
        return 'اطلاعات واردشده نامعتبر است';

      case 401:
        return 'ایمیل یا رمز عبور اشتباه است';

      case 403:
        return 'حساب کاربری شما هنوز تأیید نشده است';

      case 409:
        return 'این ایمیل یا نام کاربری قبلاً ثبت شده است';

      case 500:
        return 'خطایی در سرور رخ داده است';

      default:
        return error.message;
    }
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final auth = ref.read(authRepositoryProvider);

      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (widget.isRegister) {
        await auth.register(
          email: email,
          username: _usernameController.text.trim(),
          password: password,
          displayName: _displayNameController.text.trim(),
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ثبت‌نام با موفقیت انجام شد')),
        );

        context.go(
          Uri(
            path: '/verify-otp',
            queryParameters: {'email': email, 'initial_sent': '1'},
          ).toString(),
        );
      } else {
        await auth.login(email: email, password: password);

        if (!mounted) return;

        await ref.read(sessionControllerProvider).signedIn();
      }
    } on ApiException catch (error) {
      if (!mounted) return;

      setState(() {
        _error = _getErrorMessage(error);
      });
    } on FormatException catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'ساختار پاسخ سرور نامعتبر است';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'خطای غیرمنتظره‌ای رخ داد';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _openVerification() {
    final email = _emailController.text.trim();

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _error = 'ابتدا ایمیل معتبر خود را وارد کنید';
      });
      return;
    }

    context.go(
      Uri(path: '/verify-otp', queryParameters: {'email': email}).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.isRegister;

    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: isRegister ? 'ثبت‌نام در Soundify' : 'ورود به Soundify',
      ),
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
                  SoundifyAuthHeader(
                    title: isRegister ? 'ساخت حساب کاربری' : 'خوش آمدید!',
                    description: isRegister
                        ? 'کتابخانه موسیقی خودت را بساز.'
                        : 'به کتابخانه و موسیقی‌های موردعلاقه‌ات برگرد.',
                  ),
                  const SizedBox(height: SoundifySpacing.lg),

                  // Registration-only fields
                  if (isRegister) ...[
                    TextFormField(
                      controller: _usernameController,
                      enabled: !_loading,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.username],
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'نام کاربری',
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'نام کاربری را وارد کنید';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _displayNameController,
                      enabled: !_loading,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'نام نمایشی (اختیاری)',
                        prefixIcon: Icon(Icons.badge_outlined),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],

                  // Email
                  TextFormField(
                    controller: _emailController,
                    enabled: !_loading,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'ایمیل',
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'ایمیل را وارد کنید';
                      }

                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                      if (!emailRegex.hasMatch(value.trim())) {
                        return 'ایمیل معتبر وارد کنید';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_loading,
                    obscureText: !_showPassword,
                    textDirection: TextDirection.ltr,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    autofillHints: [
                      isRegister
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    onFieldSubmitted: (_) {
                      if (!_loading) {
                        _submit();
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'رمز عبور',
                      prefixIcon: const Icon(Icons.lock),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _showPassword ? 'پنهان کردن رمز عبور' : 'نمایش رمز عبور',
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: _loading ? null : () {
                          setState(() {
                            _showPassword = !_showPassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'رمز عبور را وارد کنید';
                      }

                      if (isRegister && value.length < 8) {
                        return 'رمز عبور باید حداقل ۸ کاراکتر باشد';
                      }

                      return null;
                    },
                  ),

                  // Error message
                  if (_error != null) ...[
                    const SizedBox(height: 16),

                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Submit button
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isRegister ? 'ثبت‌نام' : 'ورود'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Switch login/register
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () {
                            context.go(isRegister ? '/login' : '/register');
                          },
                    child: Text(
                      isRegister
                          ? 'قبلاً ثبت‌نام کرده‌اید؟ ورود'
                          : 'حساب ندارید؟ ثبت‌نام',
                    ),
                  ),

                  if (!isRegister) ...[
                    const SizedBox(height: 8),

                    TextButton.icon(
                      onPressed: _loading
                          ? null
                          : () => context.go('/forgot-password'),
                      icon: const Icon(Icons.lock_reset),
                      label: const Text('رمز عبورم را فراموش کرده‌ام'),
                    ),
                  ],

                  if (!isRegister) ...[
                    const SizedBox(height: 8),

                    TextButton.icon(
                      onPressed: _loading ? null : _openVerification,
                      icon: const Icon(Icons.mark_email_unread_outlined),
                      label: const Text('حسابم تأیید نشده / ارسال مجدد کد'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
