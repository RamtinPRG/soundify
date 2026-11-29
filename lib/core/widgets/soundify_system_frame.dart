import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/colors.dart';
import '../design_system/system_ui.dart';

/// Paint the window to its physical edges while keeping interactive content
/// clear of the side cutouts and bottom navigation area, even on pages whose
/// optional bottom mini-player has collapsed.
///
/// Top padding remains the responsibility of AppBar or a screen's SafeArea.
/// SafeArea removes the consumed padding from descendant MediaQuery data, so
/// existing nested SafeAreas do not add the same inset again. Keyboard insets
/// remain available to Scaffold's normal resize behavior.
class SoundifySystemFrame extends StatelessWidget {
  const SoundifySystemFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SoundifySystemUi.overlayStyle,
      child: ColoredBox(
        color: SoundifyColors.canvas,
        child: SafeArea(top: false, child: child),
      ),
    );
  }
}
