import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/motion.dart';

/// A shared transition for pushed browsing and settings pages.
Page<void> soundifyDetailPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final reducedMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.name ?? state.path,
    child: child,
    transitionDuration: reducedMotion
        ? Duration.zero
        : SoundifyMotion.emphasized,
    reverseTransitionDuration: reducedMotion
        ? Duration.zero
        : SoundifyMotion.standard,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SoundifyDetailTransition(animation: animation, child: child);
    },
  );
}

class SoundifyDetailTransition extends StatelessWidget {
  const SoundifyDetailTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Keep the transition widget structure stable when accessibility settings
    // change, so the detail screen does not lose its local state.
    final Animation<double> progress = MediaQuery.disableAnimationsOf(context)
        ? const AlwaysStoppedAnimation<double>(1)
        : animation.drive(CurveTween(curve: SoundifyMotion.curve));
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        // SlideTransition mirrors the horizontal offset for RTL layouts.
        textDirection: Directionality.of(context),
        position: progress.drive(
          Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}
