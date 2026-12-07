import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

/// 宿主 App：只负责主题与路由装配，不包含任何业务逻辑。
class SuperApp extends StatelessWidget {
  const SuperApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '满灵',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
