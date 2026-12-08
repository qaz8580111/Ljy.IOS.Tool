import 'package:app_core/app_core.dart';
import 'package:business_api/business_api.dart';
import 'package:feature_anniversary/feature_anniversary.dart';
import 'package:feature_attendance/feature_attendance.dart';
import 'package:feature_blog/feature_blog.dart';
import 'package:feature_ledger/feature_ledger.dart';
import 'package:feature_mortgage/feature_mortgage.dart';
import 'package:feature_reader/feature_reader.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'router/go_router_route_service.dart';
import 'router/host_router.dart';
import 'services/host_auth_service.dart';
import 'services/my_apps_service.dart';
import 'services/workspace_edit_controller.dart';

/// 启动流程：注册基础设施 -> 预加载指定模块 -> 装配路由 -> 运行宿主。
///
/// 接入业务时只需在 modules 列表追加模块实例，「全部应用」宫格会自动出现；
/// 用户把它加入「我的应用」后，底部 Tab 与路由分支由 [HostRouter] 自动生成。
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ServiceLocator locator = ServiceLocator.instance;
  locator.registerSingleton<AppLogger>(const ConsoleAppLogger());
  locator.registerSingleton<AppEventBus>(AppEventBus());
  locator.registerSingleton<HostBridge>(HostBridge());

  final HostAuthService auth = await HostAuthService.create();
  locator.registerSingleton<AuthService>(auth);

  final ModuleRuntime runtime = ModuleRuntime(
    locator,
    modules: const <AppModule>[
      ReaderModule(),
      AttendanceModule(),
      BlogModule(),
      LedgerModule(),
      AnniversaryModule(),
      MortgageModule(),
    ],
  );
  await runtime.preload();

  final MyAppsService myApps = await MyAppsService.create(
    availableIds:
        runtime.modules.map((AppModule module) => module.manifest.id).toSet(),
  );
  locator.registerSingleton<MyAppsService>(myApps);
  locator.registerSingleton<WorkspaceEditController>(WorkspaceEditController());

  final HostRouter hostRouter = HostRouter(runtime: runtime, myApps: myApps);
  locator.registerSingleton<RouteService>(
    GoRouterRouteService(() => hostRouter.router),
  );

  runApp(SuperApp(hostRouter: hostRouter));
}
