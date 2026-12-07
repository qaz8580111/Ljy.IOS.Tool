import 'package:app_core/app_core.dart';
import 'package:go_router/go_router.dart';

/// [RouteService] 的 go_router 实现，收敛所有模块的导航入口。
class GoRouterRouteService implements RouteService {
  GoRouterRouteService(this._router);

  final GoRouter _router;

  @override
  void go(String location, {Object? extra}) => _router.go(location, extra: extra);

  @override
  Future<T?> push<T extends Object?>(String location, {Object? extra}) =>
      _router.push<T>(location, extra: extra);

  @override
  void pop<T extends Object?>([T? result]) => _router.pop<T>(result);
}
