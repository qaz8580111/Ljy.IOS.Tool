/// 业务契约层：跨模块公开的接口、路由与领域事件。
///
/// 任何业务模块都可以依赖本包，但**禁止**依赖其他业务模块包。
library;

export 'src/app_routes.dart';
export 'src/auth/auth_service.dart';
