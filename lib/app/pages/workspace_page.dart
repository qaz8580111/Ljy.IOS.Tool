import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../services/my_apps_service.dart';
import '../services/workspace_edit_controller.dart';

/// 工作台：宿主首页。
///
/// 结构：品牌卡 → 我的应用（拖拽排序）→ 全部应用。
/// 交互：长按任意图标进入编辑态，图标右上角浮出「+ / −」直接增删；
/// 点「完成」或页面空白处退出。只依赖模块元信息（[ModuleManifest]），
/// 新增业务无需修改本页面。
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key, required this.runtime});

  final ModuleRuntime runtime;

  @override
  Widget build(BuildContext context) {
    final ServiceLocator locator = ServiceLocator.instance;
    final RouteService routes = locator.locate<RouteService>();
    final MyAppsService myApps = locator.locate<MyAppsService>();
    final WorkspaceEditController edit =
        locator.locate<WorkspaceEditController>();
    final List<AppModule> modules = runtime.modules;

    return ListenableBuilder(
      listenable: edit,
      builder: (BuildContext context, Widget? child) {
        final bool editing = edit.editing;
        final List<AppModule> pinned = <AppModule>[];
        for (final String id in myApps.ids) {
          final AppModule? module = runtime.find(id);
          if (module != null) {
            pinned.add(module);
          }
        }

        return AppPage(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // 编辑态点空白退出；宫格自身已吞掉点击，不会误退出。
            onTap: editing ? edit.exit : null,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: <Widget>[
                const _WelcomeCard(),
                const SizedBox(height: 24),
                SectionHeader(
                  title: '我的应用',
                  trailing: editing
                      ? _DoneButton(onTap: edit.exit)
                      : Text(
                          '${pinned.length} 个',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9A9AA1),
                          ),
                        ),
                ),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
                  child: pinned.isEmpty
                      ? _EmptyPinned(onLongPress: () => _enterEdit(edit))
                      : _PinnedGrid(
                          modules: pinned,
                          myApps: myApps,
                          routes: routes,
                          editing: editing,
                          onEnterEdit: () => _enterEdit(edit),
                        ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: '全部应用',
                  trailing: Text(
                    editing ? '点击角标添加或移除' : '${modules.length} 个',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF9A9AA1),
                    ),
                  ),
                ),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
                  child: modules.isEmpty
                      ? const _EmptyGrid()
                      : _AllAppsGrid(
                          modules: modules,
                          myApps: myApps,
                          routes: routes,
                          editing: editing,
                          onEnterEdit: () => _enterEdit(edit),
                        ),
                ),
                const SizedBox(height: 20),
                // 版本号跟随宿主 pubspec，出口唯一，便于用户报障时对照。
                const Center(child: _VersionLabel()),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 长按进入编辑态：轻震动反馈让「按住」这一步可感知。
  void _enterEdit(WorkspaceEditController edit) {
    HapticFeedback.mediumImpact();
    edit.enter();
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

/// 编辑态「完成」：收口并退出编辑。
class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          '完成',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2F6BFF),
          ),
        ),
      ),
    );
  }
}

/// 编辑态角标：图标右上角的「−（移除）/ +（添加）」。
///
/// 视觉直径 20，外层 28 的透明热区方便手指点中；白描边保证在浅色图标上依然清晰。
class _EditBadge extends StatelessWidget {
  const _EditBadge({required this.remove, required this.onTap});

  final bool remove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 28,
        height: 28,
        child: Center(
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: remove ? const Color(0xFFE5484D) : const Color(0xFF2F6BFF),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              remove ? Icons.remove_rounded : Icons.add_rounded,
              size: 13,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// 我的应用宫格：支持拖拽换位；编辑态右上角显示「−」角标。
class _PinnedGrid extends StatelessWidget {
  const _PinnedGrid({
    required this.modules,
    required this.myApps,
    required this.routes,
    required this.editing,
    required this.onEnterEdit,
  });

  final List<AppModule> modules;
  final MyAppsService myApps;
  final RouteService routes;
  final bool editing;
  final VoidCallback onEnterEdit;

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
          _PinnedCell(
            module: module,
            myApps: myApps,
            routes: routes,
            editing: editing,
            onEnterEdit: onEnterEdit,
          ),
      ],
    );
  }
}

class _PinnedCell extends StatelessWidget {
  const _PinnedCell({
    required this.module,
    required this.myApps,
    required this.routes,
    required this.editing,
    required this.onEnterEdit,
  });

  final AppModule module;
  final MyAppsService myApps;
  final RouteService routes;
  final bool editing;
  final VoidCallback onEnterEdit;

  @override
  Widget build(BuildContext context) {
    final String id = module.manifest.id;
    final Widget tile = ModuleGridTile(
      icon: module.manifest.icon,
      title: module.manifest.title,
      // 编辑态吞掉点击，避免穿透到页面空白处而退出编辑。
      onTap: editing ? () {} : () => _openModule(routes, myApps, module),
      badge: editing
          ? _EditBadge(
              remove: true,
              onTap: () {
                HapticFeedback.selectionClick();
                myApps.remove(id);
              },
            )
          : null,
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
              onLongPress: editing ? null : onEnterEdit,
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

/// 全部应用宫格：已加入的显示勾选角标；编辑态右上角显示「+ / −」角标。
class _AllAppsGrid extends StatelessWidget {
  const _AllAppsGrid({
    required this.modules,
    required this.myApps,
    required this.routes,
    required this.editing,
    required this.onEnterEdit,
  });

  final List<AppModule> modules;
  final MyAppsService myApps;
  final RouteService routes;
  final bool editing;
  final VoidCallback onEnterEdit;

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
          _AllAppsCell(
            module: module,
            myApps: myApps,
            routes: routes,
            editing: editing,
            onEnterEdit: onEnterEdit,
          ),
      ],
    );
  }
}

class _AllAppsCell extends StatelessWidget {
  const _AllAppsCell({
    required this.module,
    required this.myApps,
    required this.routes,
    required this.editing,
    required this.onEnterEdit,
  });

  final AppModule module;
  final MyAppsService myApps;
  final RouteService routes;
  final bool editing;
  final VoidCallback onEnterEdit;

  @override
  Widget build(BuildContext context) {
    final String id = module.manifest.id;
    final bool pinned = myApps.contains(id);

    final Widget? badge;
    if (editing) {
      badge = _EditBadge(
        remove: pinned,
        onTap: () {
          HapticFeedback.selectionClick();
          if (pinned) {
            myApps.remove(id);
          } else {
            myApps.add(id);
          }
        },
      );
    } else {
      badge = pinned ? const _PinnedBadge() : null;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: editing ? null : onEnterEdit,
      child: ModuleGridTile(
        icon: module.manifest.icon,
        title: module.manifest.title,
        badge: badge,
        // 编辑态吞掉点击，避免穿透到页面空白处而退出编辑。
        onTap: editing ? () {} : () => _openModule(routes, myApps, module),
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

/// 我的应用为空时的引导态：一句居中提示，高度与一行宫格齐平。
///
/// 保留长按进入编辑态，保证空态下也能直接开始添加。
class _EmptyPinned extends StatelessWidget {
  const _EmptyPinned({required this.onLongPress});

  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: const SizedBox(
        height: 88,
        child: Center(
          child: Text(
            '快添加您的第一个应用吧',
            style: TextStyle(fontSize: 13, color: Color(0xFF9A9AA1)),
          ),
        ),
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

/// 品牌卡：左侧名称 + 标语两行，右侧品牌标记，底色径向光晕填补右侧留白。
///
/// 间距规则：名称与标语 10px（小于正文行距，形成一组），标题字距 1、标语字距 0.5，
/// 让两行左边缘对齐又能分辨层级；标语不再重复应用名，避免同词连读。
class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1F57E8), Color(0xFF4C86FF)],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -36,
            top: -56,
            child: Container(
              width: 168,
              height: 168,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[Color(0x33FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            child: Row(
              children: <Widget>[
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '满灵',
                        style: TextStyle(
                          fontSize: 26,
                          height: 1.15,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        '真的蛮灵的',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          letterSpacing: 0.5,
                          color: Color(0xB3FFFFFF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  child: const Text(
                    '灵',
                    style: TextStyle(
                      fontSize: 26,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 首页底部版本号：只读 [AppInfo.label]，不感知任何业务模块。
class _VersionLabel extends StatelessWidget {
  const _VersionLabel();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppInfo.label,
      style: const TextStyle(
        fontSize: 12,
        height: 1.4,
        letterSpacing: 0.4,
        color: Color(0xFFB0B0B8),
      ),
    );
  }
}
