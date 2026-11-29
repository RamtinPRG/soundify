import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/text_formatters.dart';
import 'package:soundify/core/design_system/typography.dart';
import 'package:soundify/core/widgets/soundify_auth_header.dart';

import '../providers/onboarding_controller.dart';

import 'package:soundify/core/widgets/soundify_logo.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

const _slides = [
  _OnboardingSlide(
    icon: Icons.headphones_rounded,
    title: 'موسیقی، همیشه همراه تو',
    description:
        'آهنگ‌های موردعلاقه‌ات را کشف کن '
        'و هر جا که هستی به آن‌ها گوش بده.',
  ),
  _OnboardingSlide(
    icon: Icons.library_music_rounded,
    title: 'کتابخانه مخصوص تو',
    description:
        'آهنگ‌هایت را ذخیره کن و '
        'پلی‌لیست‌های شخصی خودت را بساز.',
  ),
  _OnboardingSlide(
    icon: Icons.fingerprint_rounded,
    title: 'تجربه‌ای ساده و امن',
    description:
        'با ورود امن و احراز هویت بیومتریک '
        'از حساب خود محافظت کن.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();

  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToPage(int page) async {
    if (!_pageController.hasClients || page < 0 || page >= _slides.length) {
      return;
    }

    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.emphasized,
    );
    if (duration == Duration.zero) {
      _pageController.jumpToPage(page);
      return;
    }
    await _pageController.animateToPage(
      page,
      duration: duration,
      curve: SoundifyMotion.curve,
    );
  }

  Future<void> _finish() async {
    try {
      await ref.read(onboardingControllerProvider).complete();

      // The router handles navigation automatically.
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ذخیره تنظیمات انجام نشد. '
            'لطفاً دوباره تلاش کنید.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(onboardingControllerProvider);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, child) {
            final saving = controller.isSaving;

            final enabled =
                !saving && controller.status == OnboardingStatus.required;

            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: SoundifySpacing.sm,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SoundifyLogo(size: 36, showName: false),

                          const SizedBox(width: 4),

                          Text('Soundify', style: theme.textTheme.titleLarge),
                        ],
                      ),

                      TextButton(
                        onPressed: enabled ? _finish : null,
                        child: const Text('رد کردن'),
                      ),
                    ],
                  ),
                ),

                // Introduction pages
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: enabled
                        ? null
                        : const NeverScrollableScrollPhysics(),
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return _SlideContent(slide: _slides[index]);
                    },
                  ),
                ),

                // Page indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => Semantics(
                      button: true,
                      selected: index == _currentPage,
                      label: 'صفحه ${toPersianDigits((index + 1).toString())}',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: enabled ? () => _goToPage(index) : null,
                        child: SizedBox.square(
                          dimension: 48,
                          child: Center(
                            child: AnimatedContainer(
                              duration: SoundifyMotion.durationOf(
                                context,
                                SoundifyMotion.standard,
                              ),
                              width: index == _currentPage ? 28 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: index == _currentPage
                                    ? colors.primary
                                    : colors.outlineVariant,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Navigation controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        onPressed: !enabled
                            ? null
                            : _isLastPage
                            ? _finish
                            : () => _goToPage(_currentPage + 1),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: saving
                            ? MediaQuery.disableAnimationsOf(context)
                                  ? const Text('در حال ذخیره…')
                                  : const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                            : Text(_isLastPage ? 'شروع کنیم' : 'بعدی'),
                      ),

                      const SizedBox(height: 8),

                      TextButton(
                        onPressed: !enabled || _currentPage == 0
                            ? null
                            : () => _goToPage(_currentPage - 1),
                        child: const Text('قبلی'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48)
                  .clamp(0.0, double.infinity)
                  .toDouble(),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SoundifyAuthIllustration(
                  icon: slide.icon,
                  size: (constraints.maxHeight * 0.42)
                      .clamp(80.0, 184.0)
                      .toDouble(),
                ),

                const SizedBox(height: SoundifySpacing.lg),

                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: SoundifyTypography.pageTitle,
                ),

                const SizedBox(height: 16),

                Text(
                  slide.description,
                  textAlign: TextAlign.center,
                  style: SoundifyTypography.bodyLarge.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
