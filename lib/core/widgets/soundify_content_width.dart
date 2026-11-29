import 'package:material_ui/material_ui.dart';

/// Bounds horizontal content without imposing a fixed height or text scale.
class SoundifyContentWidth extends StatelessWidget {
  const SoundifyContentWidth({
    super.key,
    required this.maxWidth,
    required this.child,
  });

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
