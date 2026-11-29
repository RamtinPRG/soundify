import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/auth/logout_action.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';

import '../providers/profile_providers.dart';
import 'widgets/profile_header.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';
import 'package:soundify/core/widgets/soundify_section_header.dart';
import 'package:soundify/core/widgets/soundify_skeleton.dart';
import 'package:soundify/core/widgets/soundify_state_view.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _refresh() async {
    try {
      final output = ref.refresh(userProfileProvider.future);
      await output;
    } catch (_) {
      // The provider exposes the error to the UI.
    }
  }

  Future<void> _confirmLogout() async {
    if (_loggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خروج از حساب'),
        content: const Text('آیا می‌خواهید از حساب کاربری خود خارج شوید؟'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _loggingOut = true;
    });

    try {
      await logoutCurrentUser(context, ref);
    } finally {
      if (mounted) {
        setState(() {
          _loggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: SoundifyAppBar(
        context: context,
        title: 'پروفایل کاربری',
        actions: [
          IconButton(
            tooltip: 'به‌روزرسانی',
            onPressed: _loggingOut ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      bottomNavigationBar: const MiniPlayer(respectBottomInset: true),

      body: SafeArea(
        bottom: false,
        child: SoundifyContentWidth(
          maxWidth: SoundifySizing.detailContentMaxWidth,
          child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(SoundifySpacing.md),
            children: [
              ...profile.when<List<Widget>>(
                data: (user) => [
                  ProfileHeader(user: user),

                  const SizedBox(height: 24),

                  const SoundifySectionHeader(title: 'اطلاعات حساب'),

                  const SizedBox(height: 12),

                  Card(
                    child: Column(
                      children: [
                        _InfoTile(
                          icon: Icons.person_outline,
                          label: 'نام کاربری',
                          value: user.username,
                        ),

                        const Divider(height: 1),

                        _InfoTile(
                          icon: Icons.email_outlined,
                          label: 'ایمیل',
                          value: user.email,
                        ),

                        const Divider(height: 1),

                        _InfoTile(
                          icon: Icons.calendar_today_outlined,
                          label: 'تاریخ عضویت',
                          value: _formatDate(user.createdAt),
                        ),
                      ],
                    ),
                  ),
                ],

                loading: () => [
                  const SoundifySkeleton(height: 180),
                  const SizedBox(height: SoundifySpacing.lg),
                  const SoundifySkeleton(height: 144),
                ],
                error: (error, stackTrace) => [
                  SoundifyErrorState(
                    title: 'دریافت اطلاعات حساب انجام نشد',
                    onRetry: _refresh,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text('تنظیمات', style: theme.textTheme.titleMedium),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.security_rounded),
                      title: const Text('تنظیمات امنیتی'),
                      subtitle: const Text(
                        'احراز هویت بیومتریک و امنیت دستگاه',
                      ),
                      trailing: const SoundifyForwardChevron(),
                      onTap: _loggingOut
                          ? null
                          : () {
                              context.push('/security');
                            },
                    ),

                    const Divider(height: 1),

                    ListTile(
                      leading: _loggingOut
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.logout_rounded, color: colors.error),
                      title: Text(
                        'خروج از حساب کاربری',
                        style: TextStyle(color: colors.error),
                      ),
                      enabled: !_loggingOut,
                      onTap: _confirmLogout,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(
        value,
        textDirection: TextDirection.ltr,
        textAlign: Directionality.of(context) == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.left,
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) {
    return 'نامشخص';
  }

  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');

  return '${date.year}/$month/$day';
}
