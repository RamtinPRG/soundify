import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/player/presentation/widgets/mini_player.dart';
import 'widgets/soundify_bottom_navigation.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _switchTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,

      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),

          SoundifyBottomNavigation(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _switchTab,
          ),
        ],
      ),
    );
  }
}
