import 'package:material_ui/material_ui.dart';

import '../../design_system/responsive_layout.dart';
import '../../design_system/sizing.dart';
import '../../widgets/soundify_content_width.dart';
import 'soundify_bottom_navigation.dart';

/// Keeps the body in the same element-tree position when the viewport changes.
/// Selection remains owned by the caller (GoRouter in the application).
class SoundifyAdaptiveShell extends StatelessWidget {
  const SoundifyAdaptiveShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    required this.miniPlayer,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final Widget miniPlayer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = SoundifyLayout.useNavigationRail(constraints.maxWidth);

        return Scaffold(
          body: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: useRail ? SoundifySizing.navigationRailWidth : 0,
                child: useRail
                    ? SoundifyNavigationRail(
                        selectedIndex: selectedIndex,
                        onDestinationSelected: onDestinationSelected,
                      )
                    : null,
              ),
              Expanded(
                child: SoundifyContentWidth(
                  maxWidth: SoundifySizing.browsingContentMaxWidth,
                  child: body,
                ),
              ),
            ],
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SoundifyContentWidth(
                maxWidth: SoundifySizing.browsingContentMaxWidth,
                child: miniPlayer,
              ),
              if (!useRail)
                SoundifyBottomNavigation(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                ),
            ],
          ),
        );
      },
    );
  }
}
