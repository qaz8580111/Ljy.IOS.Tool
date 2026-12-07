import 'dart:async';

import 'package:business_api/business_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地模拟登录：输入 userId 即视为登录，并持久化到本地。
///
/// 接入真实账号体系时，只需替换宿主对 [AuthService] 的注册实现。
class HostAuthService implements AuthService {
  HostAuthService._(this._prefs, this._userId);

  static const String _userIdKey = 'auth.user_id';

  /// 联调期固定 UserToken：宿主未接入真实登录前，阅读接口统一使用该值。
  static const String defaultUserId = '0b923b14-3592-42e1-a70a-502a04262626';

  static Future<HostAuthService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // 写死该 Token，避免历史输入的旧 ID 让书架返回空数据。
    await prefs.setString(_userIdKey, defaultUserId);
    return HostAuthService._(prefs, defaultUserId);
  }

  final SharedPreferences _prefs;
  final StreamController<String?> _changes =
      StreamController<String?>.broadcast();

  String? _userId;

  @override
  String? get userId => _userId;

  @override
  bool get isLoggedIn => _userId != null;

  @override
  Stream<String?> get changes => _changes.stream;

  @override
  Future<void> signIn(String userId) async {
    final String trimmed = userId.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('userId 不能为空');
    }
    await _prefs.setString(_userIdKey, trimmed);
    _userId = trimmed;
    _changes.add(trimmed);
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_userIdKey);
    _userId = null;
    _changes.add(null);
  }
}
