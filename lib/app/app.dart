import 'package:app_ui/app_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'router/host_router.dart';

/// 宿主 App：只负责主题与路由装配，不包含任何业务逻辑。
///
/// 「我的应用」增删/排序会触发 [HostRouter] 重建路由表，
/// 这里监听变化并把新的 [routerConfig] 交给 [MaterialApp.router]。
class SuperApp extends StatefulWidget {
  const SuperApp({super.key, required this.hostRouter});

  final HostRouter hostRouter;

  @override
  State<SuperApp> createState() => _SuperAppState();
}

class _SuperAppState extends State<SuperApp> {
  @override
  void initState() {
    super.initState();
    widget.hostRouter.addListener(_handleRouterChanged);
  }

  @override
  void didUpdateWidget(SuperApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hostRouter != widget.hostRouter) {
      oldWidget.hostRouter.removeListener(_handleRouterChanged);
      widget.hostRouter.addListener(_handleRouterChanged);
    }
  }

  @override
  void dispose() {
    widget.hostRouter.removeListener(_handleRouterChanged);
    super.dispose();
  }

  void _handleRouterChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '满灵',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: widget.hostRouter.router,
    );
  }
}
