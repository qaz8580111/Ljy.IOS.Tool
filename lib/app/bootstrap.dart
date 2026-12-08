import 'package:app_core/app_core.dart';
import 'package:business_api/business_api.dart';
import 'package:feature_anniversary/feature_anniversary.dart';
import 'package:feature_attendance/feature_attendance.dart';
import 'package:feature_blog/feature_blog.dart';
import 'package:feature_ledger/feature_ledger.dart';
import 'package:feature_mortgage/feature_mortgage.dart';
import 'package:feature_reader/feature_reader.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'router/app_router.dart';
import 'router/go_router_route_service.dart';
import 'services/host_auth_service.dart';

/// 启动流程：注册基础设施 -> 预加载指定模块 -> 构建路由 -> 运行宿主。
///
/// 接入业务时只需在 modules 列表追加模块实例，路由表与 Tab 会自动生成。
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

  final GoRouter router = createAppRouter(runtime: runtime);
  locator.registerSingleton<RouteService>(GoRouterRouteService(router));

  runApp(SuperApp(router: router));
}
