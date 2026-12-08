import 'package:business_api/business_api.dart';
import 'package:flutter/foundation.dart';

import '../../data/attendance_exceptions.dart';
import '../../data/models/attendance_models.dart';
import '../../domain/attendance_repository.dart';
import '../../utils/attendance_date_utils.dart';

/// 工作流记录 Tab 状态：筛选条件 + 文本结果。
class AttendanceWorkflowController extends ChangeNotifier {
  AttendanceWorkflowController({required this.repository, required this.auth}) {
    final DateTime now = DateTime.now();
    startDate = DateTime(now.year, now.month - 1, now.day);
    endDate = now;
  }

  /// 类型下拉文案，与接口 type 值一一对应。
  static const List<String> typeLabels = <String>[
    '默认',
    '同步数据',
    '查询审批类型',
    '查询审批用户',
  ];
  static const List<String> typeValues = <String>[
    '',
    '同步数据',
    '查询审批类型',
    '查询审批用户',
  ];

  /// 审批类型：`全部` 对应空串。
  static const List<String> cateLabels = <String>[
    '全部',
    '加班',
    '请假',
    '报销',
    '离职',
    '工资',
    '福利',
  ];
  static const List<String> cateValues = <String>[
    '',
    '加班',
    '请假',
    '报销',
    '离职',
    '工资',
    '福利',
  ];

  final AttendanceRepository repository;
  final AuthService auth;

  late DateTime startDate;
  late DateTime endDate;
  int typeIndex = 0;
  int cateIndex = 0;

  List<WorkUser> users = const <WorkUser>[];
  bool usersLoading = false;
  String? usersError;
  String? userId;
  String? userName;

  List<String> entries = const <String>[];
  bool loading = false;
  bool searched = false;
  String? error;

  bool get isLoggedIn => auth.isLoggedIn;

  bool get needsCate => typeIndex == 2;

  bool get needsUser => typeIndex == 3;

  String get typeValue => typeValues[typeIndex];

  String get startText => attendanceFormatDate(startDate);

  String get endText => attendanceFormatDate(endDate);

  void setStartDate(DateTime value) {
    startDate = value;
    notifyListeners();
  }

  void setEndDate(DateTime value) {
    endDate = value;
    notifyListeners();
  }

  void setCateIndex(int value) {
    if (cateIndex == value) return;
    cateIndex = value;
    notifyListeners();
  }

  void selectUser(WorkUser user) {
    userId = user.appUserId;
    userName = user.name;
    notifyListeners();
  }

  /// 切换类型时清理不再生效的筛选项，并懒加载用户列表。
  Future<void> setTypeIndex(int value) async {
    if (typeIndex == value) return;
    typeIndex = value;
    if (value != 2) cateIndex = 0;
    if (value != 3) {
      userId = null;
      userName = null;
    }
    notifyListeners();
    if (value == 3 && users.isEmpty) {
      await loadUsers();
    }
  }

  Future<void> loadUsers() async {
    if (usersLoading) return;
    final String? token = auth.userId;
    if (token == null) {
      usersError = '用户未登录';
      notifyListeners();
      return;
    }

    usersLoading = true;
    usersError = null;
    notifyListeners();

    try {
      users = await repository.fetchUsers(token: token);
    } on AttendanceException catch (exception) {
      users = const <WorkUser>[];
      usersError = exception.message;
    } catch (_) {
      users = const <WorkUser>[];
      usersError = '用户列表加载失败';
    } finally {
      usersLoading = false;
      notifyListeners();
    }
  }

  /// 执行查询，返回需要 Toast 的文案；空串表示无需提示。
  Future<String> search() async {
    if (loading) return '';
    if (startDate.isAfter(endDate)) return '开始日期不能晚于结束日期';

    final String? token = auth.userId;
    if (token == null) {
      entries = const <String>[];
      searched = true;
      error = '用户未登录';
      notifyListeners();
      return '用户未登录';
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      entries = await repository.fetchWorkflow(
        token: token,
        type: typeValue,
        startDate: startText,
        endDate: endText,
        cate: needsCate ? cateValues[cateIndex] : '',
        userId: needsUser ? (userId ?? '') : '',
      );
      searched = true;
      return entries.isEmpty ? '未查询到数据' : '查询成功';
    } on AttendanceException catch (exception) {
      entries = const <String>[];
      searched = true;
      error = exception.message;
      return exception.message;
    } catch (_) {
      entries = const <String>[];
      searched = true;
      error = '获取失败';
      return '获取失败';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
