import 'package:material_ui/material_ui.dart';

import '../../design_system/motion.dart';

/// Keeps every branch Navigator mounted while animating only the incoming tab.
class SoundifyBranchContainer extends StatefulWidget {
  const SoundifyBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  }) : assert(currentIndex >= 0 && currentIndex < children.length);

  final int currentIndex;
  final List<Widget> children;

  @override
  State<SoundifyBranchContainer> createState() =>
      _SoundifyBranchContainerState();
}

class _SoundifyBranchContainerState extends State<SoundifyBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: SoundifyMotion.standard,
      value: 1,
    );
    _opacity = _controller
        .drive(CurveTween(curve: SoundifyMotion.curve))
        .drive(Tween<double>(begin: 0.8, end: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion) {
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant SoundifyBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      if (_reducedMotion) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < widget.children.length; index++)
          Offstage(
            key: ValueKey(index),
            offstage: index != widget.currentIndex,
            child: TickerMode(
              enabled: index == widget.currentIndex,
              child: ExcludeFocus(
                excluding: index != widget.currentIndex,
                child: FadeTransition(
                  opacity: index == widget.currentIndex
                      ? _opacity
                      : const AlwaysStoppedAnimation<double>(1),
                  child: widget.children[index],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
