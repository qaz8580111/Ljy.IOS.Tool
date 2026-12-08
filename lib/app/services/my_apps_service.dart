import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 「我的应用」：用户在首页从「全部应用」中挑选、排序的快捷入口。
///
/// 前 [tabBarLimit] 个应用会进入底部导航栏，其余仅保留在首页宫格中展示；
/// 任何增删/排序都会持久化并通知宿主重建 Tab 分支。
class MyAppsService extends ChangeNotifier {
  MyAppsService._(this._prefs, List<String> ids) : _ids = ids;

  /// 底部导航栏最多展示的应用数量（不含首页）。
  static const int tabBarLimit = 3;

  static const String _prefsKey = 'host.my_apps.ids';

  final SharedPreferences _prefs;
  final List<String> _ids;

  /// 读取本地配置，并剔除已下线模块与重复 id，避免历史数据污染 Tab。
  static Future<MyAppsService> create({required Set<String> availableIds}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> stored = prefs.getStringList(_prefsKey) ?? const <String>[];
    final List<String> ids = <String>[];
    for (final String id in stored) {
      if (availableIds.contains(id) && !ids.contains(id)) {
        ids.add(id);
      }
    }
    return MyAppsService._(prefs, ids);
  }

  /// 完整顺序（即「我的应用」宫格的展示顺序）。
  List<String> get ids => UnmodifiableListView<String>(_ids);

  /// 实际进入底部导航栏的模块 id，最多前 [tabBarLimit] 个。
  List<String> get tabIds =>
      UnmodifiableListView<String>(_ids.take(tabBarLimit).toList(growable: false));

  bool get isEmpty => _ids.isEmpty;

  bool contains(String id) => _ids.contains(id);

  bool isInTabBar(String id) => tabIds.contains(id);

  Future<void> add(String id) async {
    if (id.isEmpty || contains(id)) {
      return;
    }
    _ids.add(id);
    await _persist();
  }

  Future<void> remove(String id) async {
    if (!_ids.remove(id)) {
      return;
    }
    await _persist();
  }

  /// 将 [movingId] 拖拽到 [targetId] 所在位置。
  Future<void> move(String movingId, String targetId) async {
    final int from = _ids.indexOf(movingId);
    final int to = _ids.indexOf(targetId);
    if (from < 0 || to < 0 || from == to) {
      return;
    }
    _ids.removeAt(from);
    _ids.insert(to, movingId);
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setStringList(_prefsKey, _ids);
    notifyListeners();
  }
}
