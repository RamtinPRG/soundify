import 'package:material_ui/material_ui.dart';

import '../../design_system/motion.dart';
import '../../design_system/sizing.dart';
import '../../design_system/spacing.dart';
import '../../design_system/typography.dart';

/// The shell owns selection and routing; this widget only renders the tabs.
class SoundifyBottomNavigation extends StatelessWidget {
  const SoundifyBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(selectedIndex >= 0 && selectedIndex < 3);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  static const _destinations = [
    (
      id: 'home',
      label: 'خانه',
      icon: Icons.home_outlined,
      selected: Icons.home,
    ),
    (
      id: 'search',
      label: 'جستجو',
      icon: Icons.search_outlined,
      selected: Icons.search,
    ),
    (
      id: 'library',
      label: 'کتابخانه',
      icon: Icons.library_music_outlined,
      selected: Icons.library_music,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < _destinations.length; i++)
                  Expanded(
                    child: _Destination(
                      id: _destinations[i].id,
                      label: _destinations[i].label,
                      icon: _destinations[i].icon,
                      selectedIcon: _destinations[i].selected,
                      selected: selectedIndex == i,
                      onTap: () => onDestinationSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Uses the same destination widgets and semantics as the compact bar.
class SoundifyNavigationRail extends StatelessWidget {
  const SoundifyNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  }) : assert(selectedIndex >= 0 && selectedIndex < 3);

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final destinations = SoundifyBottomNavigation._destinations;

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: colors.outlineVariant),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: SoundifySpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  _Destination(
                    id: destinations[i].id,
                    label: destinations[i].label,
                    icon: destinations[i].icon,
                    selectedIcon: destinations[i].selected,
                    selected: selectedIndex == i,
                    onTap: () => onDestinationSelected(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.primary : colors.onSurfaceVariant;
    final duration = SoundifyMotion.durationOf(
      context,
      SoundifyMotion.standard,
    );

    return Semantics(
      key: ValueKey('soundify-nav-$id'),
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SoundifySizing.navigationHeight,
              minWidth: SoundifySizing.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SoundifySpacing.xxs,
                vertical: SoundifySpacing.xxs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: SoundifyMotion.curve,
                    width: selected ? SoundifySizing.smallIcon : 0,
                    height: SoundifySizing.progressHeight,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: SoundifySpacing.xxs),
                  Icon(
                    selected ? selectedIcon : icon,
                    size: SoundifySizing.icon,
                    color: foreground,
                  ),
                  const SizedBox(height: SoundifySpacing.xxs),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: SoundifyTypography.label.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
