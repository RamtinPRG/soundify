import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/auth/logout_action.dart';
import 'package:soundify/core/widgets/soundify_app_bar.dart';
import 'package:soundify/core/widgets/soundify_forward_chevron.dart';
import 'package:soundify/features/player/presentation/widgets/mini_player.dart';

import '../data/models/user_profile.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _refresh() async {
    try {
      Future output = ref.refresh(userProfileProvider.future);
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
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              ...profile.when<List<Widget>>(
                data: (user) => [
                  _ProfileHeader(user: user),

                  const SizedBox(height: 24),

                  Text('اطلاعات حساب', style: theme.textTheme.titleMedium),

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
                  const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],

                error: (error, stackTrace) => [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          size: 56,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(height: 16),

                        const Text(
                          'دریافت اطلاعات حساب انجام نشد',
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        OutlinedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('تلاش مجدد'),
                        ),
                      ],
                    ),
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
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avatar = user.avatarUri;

    final placeholder = Center(
      child: Icon(
        Icons.person_rounded,
        size: 56,
        color: colors.onPrimaryContainer,
      ),
    );

    return Column(
      children: [
        CircleAvatar(
          radius: 52,
          backgroundColor: colors.primaryContainer,
          child: avatar == null
              ? placeholder
              : ClipOval(
                  child: Image.network(
                    avatar.toString(),
                    width: 104,
                    height: 104,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return placeholder;
                    },
                  ),
                ),
        ),

        const SizedBox(height: 16),

        Text(
          user.name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          '@${user.username}',
          textDirection: TextDirection.ltr,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),

        if (user.isVerified != null) ...[
          const SizedBox(height: 12),

          Chip(
            avatar: Icon(
              user.isVerified == true
                  ? Icons.verified_rounded
                  : Icons.info_outline_rounded,
              size: 18,
            ),
            label: Text(
              user.isVerified == true ? 'حساب تأیید شده' : 'حساب تأیید نشده',
            ),
          ),
        ],
      ],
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
        textAlign: TextAlign.right,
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
