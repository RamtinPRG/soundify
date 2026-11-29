import 'package:material_ui/material_ui.dart';

import '../design_system/sizing.dart';

/// Decorative forward-navigation affordance, not a playback control.
class SoundifyForwardChevron extends StatelessWidget {
  const SoundifyForwardChevron({
    super.key,
    this.color,
    this.size = SoundifySizing.icon,
  });

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ExcludeSemantics(
      child: Icon(
        rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        // Direction is resolved above. Do not mirror the icon a second time.
        textDirection: TextDirection.ltr,
        color: color,
        size: size,
      ),
    );
  }
}
