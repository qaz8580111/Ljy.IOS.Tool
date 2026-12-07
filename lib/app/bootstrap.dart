import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'router/app_router.dart';
import 'router/go_router_route_service.dart';

/// 启动流程：注册基础设施 -> 预加载指定模块 -> 构建路由 -> 运行宿主。
///
/// 当前为框架态：modules 为空，App 只有工作台页面。
/// 接入业务时只需在 modules 列表追加模块实例，路由表与 Tab 会自动生成。
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ServiceLocator locator = ServiceLocator.instance;
  locator.registerSingleton<AppLogger>(const ConsoleAppLogger());
  locator.registerSingleton<AppEventBus>(AppEventBus());
  locator.registerSingleton<HostBridge>(HostBridge());

  final ModuleRuntime runtime = ModuleRuntime(
    locator,
    modules: const <AppModule>[
      // 在此注册业务模块，例如：ToolsModule(), ReaderModule(), FinanceModule()
    ],
  );
  await runtime.preload();

  final GoRouter router = createAppRouter(runtime: runtime);
  locator.registerSingleton<RouteService>(GoRouterRouteService(router));

  runApp(SuperApp(router: router));
}
