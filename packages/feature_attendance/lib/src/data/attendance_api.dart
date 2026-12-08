import 'models/attendance_models.dart';

/// 考勤接口契约，对应服务端 `api/WorkDd/*`。
///
/// 所有接口都以 [token] 作为 `UserToken` 请求头，服务端返回
/// `{Code, Message, Data}` 包裹结构。
abstract interface class AttendanceApi {
  /// 考勤记录：`POST api/WorkDd/record/attend`，body `{type, date}`。
  Future<List<AttendRecord>> fetchAttend({
    required String token,
    required String type,
    required String date,
  });

  /// 工作流记录：`POST api/WorkDd/record/workflow`，
  /// body `{type, startdate, enddate, cate, userId}`，返回纯文本数组。
  Future<List<String>> fetchWorkflow({
    required String token,
    required String type,
    required String startDate,
    required String endDate,
    required String cate,
    required String userId,
  });

  /// 加班统计：`GET api/WorkDd/data/jbinfo`，返回「月份 → 人员列表」。
  Future<Map<String, List<JbRecord>>> fetchJbInfo({required String token});

  /// 审批用户列表：`GET api/WorkDd/user/list`。
  Future<List<WorkUser>> fetchUsers({required String token});
}
