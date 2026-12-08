import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../services/my_apps_service.dart';

/// 工作台：宿主首页。
///
/// 结构：品牌卡 → 我的应用（拖拽排序、长按移除）→ 全部应用（长按添加）。
/// 只依赖模块元信息（[ModuleManifest]），新增业务无需修改本页面。
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key, required this.runtime});

  final ModuleRuntime runtime;

  @override
  Widget build(BuildContext context) {
    final ServiceLocator locator = ServiceLocator.instance;
    final RouteService routes = locator.locate<RouteService>();
    final MyAppsService myApps = locator.locate<MyAppsService>();
    final List<AppModule> modules = runtime.modules;

    final List<AppModule> pinned = <AppModule>[];
    for (final String id in myApps.ids) {
      final AppModule? module = runtime.find(id);
      if (module != null) {
        pinned.add(module);
      }
    }

    return AppPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          _WelcomeCard(moduleCount: modules.length),
          const SizedBox(height: 24),
          SectionHeader(
            title: '我的应用',
            trailing: Text(
              _pinnedHint(pinned),
              style: const TextStyle(fontSize: 12, color: Color(0xFF9A9AA1)),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
            child: pinned.isEmpty
                ? const _EmptyPinned()
                : _PinnedGrid(modules: pinned, myApps: myApps, routes: routes),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: '全部应用',
            trailing: Text(
              '${modules.length} 个',
              style: const TextStyle(fontSize: 12, color: Color(0xFF9A9AA1)),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
            child: modules.isEmpty
                ? const _EmptyGrid()
                : _AllAppsGrid(modules: modules, myApps: myApps, routes: routes),
          ),
        ],
      ),
    );
  }

  String _pinnedHint(List<AppModule> pinned) {
    if (pinned.isEmpty) {
      return '长按添加';
    }
    if (pinned.length > MyAppsService.tabBarLimit) {
      return '前 ${MyAppsService.tabBarLimit} 个显示在底栏';
    }
    return '长按移除 · 拖拽排序';
  }
}

/// 打开模块：已在底栏的走 Tab 切换，其余保持全屏 push（可返回）。
void _openModule(RouteService routes, MyAppsService myApps, AppModule module) {
  final String location = module.manifest.routePrefix;
  if (myApps.isInTabBar(module.manifest.id)) {
    routes.go(location);
  } else {
    routes.push<void>(location);
  }
}

/// 全部应用长按：提供「添加到我的应用」。
Future<void> _showAddActions(
  BuildContext context,
  MyAppsService myApps,
  AppModule module,
) {
  final bool added = myApps.contains(module.manifest.id);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (BuildContext sheetContext) => _ModuleActionSheet(
      module: module,
      actions: <Widget>[
        if (added)
          const _SheetMessage(text: '已在「我的应用」中')
        else
          _SheetButton(
            icon: Icons.add_rounded,
            label: '添加到我的应用',
            onTap: () {
              Navigator.of(sheetContext).pop();
              myApps.add(module.manifest.id);
            },
          ),
        const _SheetMessage(text: '前 3 个应用会显示在底部导航栏', small: true),
      ],
    ),
  );
}

/// 我的应用长按：提供「从我的应用移除」。
Future<void> _showRemoveActions(
  BuildContext context,
  MyAppsService myApps,
  AppModule module,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (BuildContext sheetContext) => _ModuleActionSheet(
      module: module,
      actions: <Widget>[
        _SheetButton(
          icon: Icons.remove_circle_outline,
          label: '从「我的应用」移除',
          destructive: true,
          onTap: () {
            Navigator.of(sheetContext).pop();
            myApps.remove(module.manifest.id);
          },
        ),
      ],
    ),
  );
}

class _ModuleActionSheet extends StatelessWidget {
  const _ModuleActionSheet({required this.module, required this.actions});

  final AppModule module;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0x1F2F6BFF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      module.manifest.icon,
                      size: 23,
                      color: const Color(0xFF2F6BFF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          module.manifest.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111114),
                          ),
                        ),
                        if (module.manifest.description.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            module.manifest.description,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: Color(0xFF9A9AA1),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(mainAxisSize: MainAxisSize.min, children: actions),
            ),
            const SizedBox(height: 8),
            _CancelButton(onTap: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final Color color =
        destructive ? const Color(0xFFE5484D) : const Color(0xFF2F6BFF);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetMessage extends StatelessWidget {
  const _SheetMessage({required this.text, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: small ? 10 : 16),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: small ? 11 : 14,
          color: const Color(0xFF9A9AA1),
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Text(
          '取消',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF111114),
          ),
        ),
      ),
    );
  }
}

/// 我的应用宫格：支持拖拽换位与长按移除。
class _PinnedGrid extends StatelessWidget {
  const _PinnedGrid({
    required this.modules,
    required this.myApps,
    required this.routes,
  });

  final List<AppModule> modules;
  final MyAppsService myApps;
  final RouteService routes;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 4,
      childAspectRatio: 0.86,
      children: <Widget>[
        for (final AppModule module in modules)
          _PinnedCell(module: module, myApps: myApps, routes: routes),
      ],
    );
  }
}

class _PinnedCell extends StatelessWidget {
  const _PinnedCell({
    required this.module,
    required this.myApps,
    required this.routes,
  });

  final AppModule module;
  final MyAppsService myApps;
  final RouteService routes;

  @override
  Widget build(BuildContext context) {
    final String id = module.manifest.id;
    final Widget tile = ModuleGridTile(
      icon: module.manifest.icon,
      title: module.manifest.title,
      onTap: () => _openModule(routes, myApps, module),
    );

    return DragTarget<String>(
      onWillAcceptWithDetails: (DragTargetDetails<String> details) =>
          details.data != id,
      onAcceptWithDetails: (DragTargetDetails<String> details) =>
          myApps.move(details.data, id),
      builder: (
        BuildContext builderContext,
        List<String?> candidates,
        _,
      ) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: candidates.isEmpty
                ? Colors.transparent
                : const Color(0x142F6BFF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Draggable<String>(
            data: id,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: _TileFeedback(
              icon: module.manifest.icon,
              title: module.manifest.title,
            ),
            childWhenDragging: Opacity(opacity: 0.28, child: tile),
            child: GestureDetector(
              onLongPress: () => _showRemoveActions(context, myApps, module),
              child: tile,
            ),
          ),
        );
      },
    );
  }
}

/// 拖拽过程中跟随手指的浮层。
class _TileFeedback extends StatelessWidget {
  const _TileFeedback({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0x1F2F6BFF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 23, color: const Color(0xFF2F6BFF)),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF111114)),
            ),
          ],
        ),
      ),
    );
  }
}

/// 全部应用宫格：长按可加入「我的应用」，已加入的显示勾选角标。
class _AllAppsGrid extends StatelessWidget {
  const _AllAppsGrid({
    required this.modules,
    required this.myApps,
    required this.routes,
  });

  final List<AppModule> modules;
  final MyAppsService myApps;
  final RouteService routes;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 18,
      crossAxisSpacing: 4,
      childAspectRatio: 0.86,
      children: <Widget>[
        for (final AppModule module in modules)
          _AllAppsCell(module: module, myApps: myApps, routes: routes),
      ],
    );
  }
}

class _AllAppsCell extends StatelessWidget {
  const _AllAppsCell({
    required this.module,
    required this.myApps,
    required this.routes,
  });

  final AppModule module;
  final MyAppsService myApps;
  final RouteService routes;

  @override
  Widget build(BuildContext context) {
    final bool pinned = myApps.contains(module.manifest.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: () => _showAddActions(context, myApps, module),
      child: ModuleGridTile(
        icon: module.manifest.icon,
        title: module.manifest.title,
        badge: pinned ? const _PinnedBadge() : null,
        onTap: () => _openModule(routes, myApps, module),
      ),
    );
  }
}

class _PinnedBadge extends StatelessWidget {
  const _PinnedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: const Color(0xFF2F6BFF),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: const Icon(Icons.check_rounded, size: 9, color: Colors.white),
    );
  }
}

/// 我的应用为空时的引导态。
class _EmptyPinned extends StatelessWidget {
  const _EmptyPinned();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.add_rounded,
              size: 20,
              color: Color(0xFF2F6BFF),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              '还没有添加应用。长按下方「全部应用」中的图标即可加入。',
              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: Color(0xFF9A9AA1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 框架态占位：用一条宫格展示业务位布局，接入模块后自动替换。
class _EmptyGrid extends StatelessWidget {
  const _EmptyGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 18,
      crossAxisSpacing: 4,
      childAspectRatio: 0.86,
      children: <Widget>[
        for (int i = 0; i < 4; i++) const _EmptySlot(),
      ],
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6E7EB)),
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 22,
            color: Color(0xFFC4C4CB),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '业务位',
          style: TextStyle(fontSize: 12, color: Color(0xFFB0B0B8)),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.moduleCount});

  final int moduleCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1F57E8), Color(0xFF4C86FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            '满灵',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '满灵，真的蛮灵的',
            style: TextStyle(fontSize: 13, height: 1.5, color: Color(0xD9FFFFFF)),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '已接入 $moduleCount 个业务',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
