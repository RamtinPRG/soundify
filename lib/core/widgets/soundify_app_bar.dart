import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design_system/sizing.dart';
import '../design_system/spacing.dart';
import '../design_system/typography.dart';

/// Shared browsing header. Keep Material's automatic back button, focus,
/// semantics, system overlay handling and optional bottom widget.
class SoundifyAppBar extends AppBar {
  SoundifyAppBar({
    super.key,
    required BuildContext context,
    required String title,
    List<Widget>? actions,
    PreferredSizeWidget? bottom,
    bool automaticallyImplyLeading = true,
  }) : super(
         title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
         actions: actions,
         bottom: bottom,
         automaticallyImplyLeading: automaticallyImplyLeading,
         centerTitle: false,
         titleSpacing: SoundifySpacing.md,
         toolbarHeight: _height(context),
         titleTextStyle: SoundifyTypography.sectionTitle.copyWith(
           color: Theme.of(context).colorScheme.onSurface,
         ),
       );

  // Compute the preferred height from the same scaler used by Text. The
  // Scaffold can therefore reserve sufficient space before laying out AppBar.
  static double _height(BuildContext context) {
    final style = SoundifyTypography.sectionTitle;
    final fontSize = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return math.max(
      SoundifySizing.appBarHeight,
      fontSize * style.height! + 2 * SoundifySpacing.xs,
    );
  }
}
