import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/player/presentation/widgets/mini_player.dart';
import 'widgets/soundify_adaptive_shell.dart';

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
    return SoundifyAdaptiveShell(
      selectedIndex: navigationShell.currentIndex,
      onDestinationSelected: _switchTab,
      body: navigationShell,
      miniPlayer: const MiniPlayer(),
    );
  }
}
