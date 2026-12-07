import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// 自适应页面容器：iOS 使用原生导航栏手感，其他平台回落到 Material。
///
/// [title] 为 null 时不渲染导航栏（内容自行处理顶部安全区），
/// 适用于自定义头部的首页。
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    required this.child,
    this.actions = const <Widget>[],
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  final String? title;
  final Widget child;
  final List<Widget> actions;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final background = backgroundColor ??
        (isIOS
            ? CupertinoColors.systemGroupedBackground.resolveFrom(context)
            : Theme.of(context).scaffoldBackgroundColor);
    final hasNavigationBar = title != null;

    if (isIOS) {
      return CupertinoPageScaffold(
        backgroundColor: background,
        navigationBar: hasNavigationBar
            ? CupertinoNavigationBar(
                // 不透明导航栏：内容整体下移，避免首行内容被导航栏遮挡。
                backgroundColor: background,
                middle: Text(
                  title!,
                  style:
                      const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
                trailing: actions.isEmpty
                    ? null
                    : Row(mainAxisSize: MainAxisSize.min, children: actions),
              )
            : null,
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(top: !hasNavigationBar, child: child),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: hasNavigationBar ? AppBar(title: Text(title!), actions: actions) : null,
      body: SafeArea(top: !hasNavigationBar, child: child),
    );
  }
}
