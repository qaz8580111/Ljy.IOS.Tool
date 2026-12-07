import 'package:app_core/app_core.dart';
import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

/// 工作台：宿主首页。
///
/// 只依赖模块元信息（[ModuleManifest]），因此新增业务无需修改本页面。
/// 当前为框架态：模块列表为空时，宫格展示待接入的业务位。
class WorkspacePage extends StatelessWidget {
  const WorkspacePage({super.key, required this.runtime});

  final ModuleRuntime runtime;

  @override
  Widget build(BuildContext context) {
    final ServiceLocator locator = ServiceLocator.instance;
    final RouteService routes = locator.locate<RouteService>();
    final List<AppModule> modules = runtime.modules;

    return AppPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: <Widget>[
          _WelcomeCard(moduleCount: modules.length),
          const SizedBox(height: 24),
          SectionHeader(
            title: '全部业务',
            trailing: Text(
              '${modules.length} 个',
              style: const TextStyle(fontSize: 12, color: Color(0xFF9A9AA1)),
            ),
          ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 16),
            child: modules.isEmpty
                ? const _EmptyGrid()
                : _ModuleGrid(modules: modules, routes: routes),
          ),
          if (modules.isEmpty) ...<Widget>[
            const SizedBox(height: 12),
            const Text(
              '在 lib/app/bootstrap.dart 的 modules 列表中注册模块后，\n业务入口与底部 Tab 会自动出现。',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.6, color: Color(0xFF9A9AA1)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({required this.modules, required this.routes});

  final List<AppModule> modules;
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
          ModuleGridTile(
            icon: module.manifest.icon,
            title: module.manifest.title,
            onTap: () {
              final String location = module.manifest.routePrefix;
              if (module.manifest.showInTabBar) {
                routes.go(location);
              } else {
                routes.push<void>(location);
              }
            },
          ),
      ],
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
