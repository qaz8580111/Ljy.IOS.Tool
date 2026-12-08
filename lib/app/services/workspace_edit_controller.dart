import 'package:flutter/foundation.dart';

/// 首页宫格编辑态：长按图标进入，右上角浮出「添加 / 移除」角标。
///
/// 状态必须由 [ServiceLocator] 常驻持有，不能放在页面 State 里：
/// 任何一次增删都会让 `HostRouter` 重建 `GoRouter`（Tab 分支数量可能变化），
/// 首页 Widget 会被整体重建，页面内的局部状态无法存活，编辑态会被意外打断。
class WorkspaceEditController extends ChangeNotifier {
  bool _editing = false;

  /// 是否处于编辑态。
  bool get editing => _editing;

  /// 进入编辑态：只切换 UI 状态，不改动任何业务数据。
  void enter() {
    if (_editing) {
      return;
    }
    _editing = true;
    notifyListeners();
  }

  /// 退出编辑态。
  void exit() {
    if (!_editing) {
      return;
    }
    _editing = false;
    notifyListeners();
  }
}
