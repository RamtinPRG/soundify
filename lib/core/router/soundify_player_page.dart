import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/motion.dart';

/// Keep the route geometry fixed for the shared artwork flight. The player
/// surface fades in while the artwork travels above both pages.
Page<void> soundifyPlayerPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.name ?? state.path,
    child: child,
    transitionDuration: reduced ? Duration.zero : SoundifyMotion.emphasized,
    reverseTransitionDuration: reduced
        ? Duration.zero
        : SoundifyMotion.standard,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SoundifyPlayerTransition(animation: animation, child: child);
    },
  );
}

class SoundifyPlayerTransition extends StatelessWidget {
  const SoundifyPlayerTransition({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final progress = MediaQuery.disableAnimationsOf(context)
        ? const AlwaysStoppedAnimation<double>(1)
        : animation.drive(CurveTween(curve: SoundifyMotion.curve));
    return FadeTransition(opacity: progress, child: child);
  }
}
