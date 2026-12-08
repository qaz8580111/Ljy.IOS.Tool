import 'package:app_core/app_core.dart';
import 'package:business_api/business_api.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../services/my_apps_service.dart';
import 'app_router.dart';

/// 路由持有者：把「我的应用」的当前顺序注入路由表。
///
/// [GoRouter] 的分支在构造时固定，因此当「我的应用」增删（影响 Tab 分支数量）
/// 或排序变化时，这里会以当前定位为起点重建路由实例，再通知宿主刷新。
class HostRouter extends ChangeNotifier {
  HostRouter({required this.runtime, required this.myApps}) {
    _router = _build(AppRoutes.workspace);
    myApps.addListener(_handleMyAppsChanged);
  }

  final ModuleRuntime runtime;
  final MyAppsService myApps;

  late GoRouter _router;

  /// 当前生效的路由实例；宿主每次 build 都应从这里取最新值。
  GoRouter get router => _router;

  /// 底部导航栏对应的模块，顺序即用户在「我的应用」中的排序。
  List<AppModule> get tabModules {
    final List<AppModule> result = <AppModule>[];
    for (final String id in myApps.tabIds) {
      final AppModule? module = runtime.find(id);
      if (module != null) {
        result.add(module);
      }
    }
    return result;
  }

  GoRouter _build(String initialLocation) => createAppRouter(
        runtime: runtime,
        tabModules: tabModules,
        initialLocation: initialLocation,
      );

  void _handleMyAppsChanged() {
    final String location = _currentLocation();
    final GoRouter previous = _router;
    _router = _build(location);
    notifyListeners();
    // 新路由已挂载到下一帧后再释放旧实例，避免 Navigator 仍在引用已销毁的路由。
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
  }

  String _currentLocation() {
    final String location = _router.routerDelegate.currentConfiguration.uri.toString();
    return location.isEmpty ? AppRoutes.workspace : location;
  }

  @override
  void dispose() {
    myApps.removeListener(_handleMyAppsChanged);
    _router.dispose();
    super.dispose();
  }
}
