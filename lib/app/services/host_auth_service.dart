import 'dart:async';

import 'package:business_api/business_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本地模拟登录：输入 userId 即视为登录，并持久化到本地。
///
/// 接入真实账号体系时，只需替换宿主对 [AuthService] 的注册实现。
class HostAuthService implements AuthService {
  HostAuthService._(this._prefs, this._userId);

  static const String _userIdKey = 'auth.user_id';

  static Future<HostAuthService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return HostAuthService._(prefs, prefs.getString(_userIdKey));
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
