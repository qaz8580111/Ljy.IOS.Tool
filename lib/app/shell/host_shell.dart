import 'package:app_core/app_core.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// 宿主 Tab 外壳：首页 + 「我的应用」中进入底栏的业务模块（最多 3 个）。
///
/// 每个 Tab 由 go_router 的 StatefulShellBranch 提供独立导航栈，
/// 切换 Tab 不会丢失业务页面状态；「我的应用」为空时整条底栏自动隐藏。
class HostShell extends StatelessWidget {
  const HostShell({
    super.key,
    required this.navigationShell,
    required this.modules,
  });

  final StatefulNavigationShell navigationShell;
  final List<AppModule> modules;

  @override
  Widget build(BuildContext context) {
    final List<_TabDestination> destinations = <_TabDestination>[
      const _TabDestination(
        label: '首页',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      for (final AppModule module in modules)
        _TabDestination(
          label: module.manifest.title,
          icon: module.manifest.icon,
          selectedIcon: module.manifest.icon,
        ),
    ];

    return Scaffold(
      body: navigationShell,
      // 未接入 Tab 级业务时不显示底栏，保持纯宿主视口。
      bottomNavigationBar: destinations.length > 1
          ? _AppTabBar(
              currentIndex: navigationShell.currentIndex,
              destinations: destinations,
              onSelected: (int index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            )
          : null,
    );
  }
}

class _TabDestination {
  const _TabDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _AppTabBar extends StatelessWidget {
  const _AppTabBar({
    required this.currentIndex,
    required this.destinations,
    required this.onSelected,
  });

  final int currentIndex;
  final List<_TabDestination> destinations;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final Color selectedColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        border: Border(
          top: BorderSide(
            color: CupertinoColors.separator.resolveFrom(context),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 52,
          child: Row(
            children: <Widget>[
              for (int i = 0; i < destinations.length; i++)
                Expanded(
                  child: _TabButton(
                    destination: destinations[i],
                    selected: i == currentIndex,
                    selectedColor: selectedColor,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.destination,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  final _TabDestination destination;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? selectedColor : const Color(0xFF9A9AA1);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              selected ? destination.selectedIcon : destination.icon,
              size: 23,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              destination.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                height: 1.1,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
