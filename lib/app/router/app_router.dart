import 'package:app_core/app_core.dart';
import 'package:business_api/business_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../pages/login_page.dart';
import '../pages/not_found_page.dart';
import '../pages/workspace_page.dart';
import '../shell/host_shell.dart';
import 'adaptive_page.dart';
import 'module_gate.dart';

/// 全局路由表：由模块清单自动生成，宿主不写死任何业务页面。
///
/// - [tabModules] 为「我的应用」中进入底部导航栏的模块（最多 3 个），
///   进入 [StatefulShellRoute]，每个 Tab 拥有独立导航栈；
/// - 其余模块挂载在根 Navigator，通过 push 全屏打开，并保留可返回的导航栈；
/// - 所有子路由统一包一层 [ModuleGate]，实现首次进入时懒激活。
GoRouter createAppRouter({
  required ModuleRuntime runtime,
  required List<AppModule> tabModules,
  String initialLocation = AppRoutes.workspace,
}) {
  final Set<String> tabIds =
      tabModules.map((AppModule module) => module.manifest.id).toSet();

  return GoRouter(
    initialLocation: initialLocation,
    debugLogDiagnostics: kDebugMode,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) =>
            HostShell(navigationShell: navigationShell, modules: tabModules),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.workspace,
                name: 'workspace',
                pageBuilder: (BuildContext context, GoRouterState state) =>
                    buildAdaptivePage(
                  key: state.pageKey,
                  child: WorkspacePage(runtime: runtime),
                ),
              ),
            ],
          ),
          for (final AppModule module in tabModules)
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: module.manifest.routePrefix,
                  name: module.manifest.id,
                  pageBuilder: (BuildContext context, GoRouterState state) =>
                      _buildModulePage(
                    module: module,
                    runtime: runtime,
                    key: state.pageKey,
                    builder: (BuildContext context) => module.buildEntry(context),
                  ),
                  routes: <RouteBase>[
                    for (final ModuleRoute route in module.routes)
                      _buildModuleSubRoute(
                        module: module,
                        runtime: runtime,
                        route: route,
                      ),
                  ],
                ),
              ],
            ),
        ],
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            buildAdaptivePage(key: state.pageKey, child: const LoginPage()),
      ),
      for (final AppModule module
          in runtime.modules.where((AppModule module) => !tabIds.contains(module.manifest.id)))
        GoRoute(
          path: module.manifest.routePrefix,
          name: module.manifest.id,
          pageBuilder: (BuildContext context, GoRouterState state) =>
              _buildModulePage(
            module: module,
            runtime: runtime,
            key: state.pageKey,
            builder: (BuildContext context) => module.buildEntry(context),
          ),
          routes: <RouteBase>[
            for (final ModuleRoute route in module.routes)
              _buildModuleSubRoute(module: module, runtime: runtime, route: route),
          ],
        ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        NotFoundPage(location: state.uri.toString()),
  );
}

GoRoute _buildModuleSubRoute({
  required AppModule module,
  required ModuleRuntime runtime,
  required ModuleRoute route,
}) {
  return GoRoute(
    path: route.relativePath,
    name: route.routeName(module.manifest.id),
    pageBuilder: (BuildContext context, GoRouterState state) => _buildModulePage(
      module: module,
      runtime: runtime,
      key: state.pageKey,
      builder: (BuildContext context) => route.builder(
        context,
        ModuleRouteContext(
          uri: state.uri,
          pathParameters: state.pathParameters,
        ),
      ),
    ),
  );
}

Page<void> _buildModulePage({
  required AppModule module,
  required ModuleRuntime runtime,
  required LocalKey key,
  required WidgetBuilder builder,
}) {
  return buildAdaptivePage(
    key: key,
    child: ModuleGate(module: module, runtime: runtime, builder: builder),
  );
}
