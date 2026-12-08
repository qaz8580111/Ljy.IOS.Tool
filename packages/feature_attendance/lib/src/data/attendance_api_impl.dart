import 'attendance_api.dart';
import 'attendance_api_client.dart';
import 'attendance_exceptions.dart';
import 'attendance_json.dart';
import 'models/attendance_models.dart';

/// 基于真实服务端 `api/WorkDd/*` 的实现。
class AttendanceApiImpl implements AttendanceApi {
  AttendanceApiImpl({AttendanceApiClient? client})
      : _client = client ?? AttendanceApiClient();

  final AttendanceApiClient _client;

  /// 「同步数据」会触发服务端实时抓取，耗时明显长于普通查询。
  static const Duration _syncTimeout = Duration(seconds: 180);

  @override
  Future<List<AttendRecord>> fetchAttend({
    required String token,
    required String type,
    required String date,
  }) async {
    final Object? data = await _client.postData(
      'api/WorkDd/record/attend',
      token: token,
      body: <String, dynamic>{'type': type, 'date': date},
      timeout: type.isEmpty ? null : _syncTimeout,
    );
    return attendanceAsMapList(data)
        .map(AttendRecord.fromJson)
        .toList(growable: false);
  }

  @override
  Future<List<String>> fetchWorkflow({
    required String token,
    required String type,
    required String startDate,
    required String endDate,
    required String cate,
    required String userId,
  }) async {
    final Object? data = await _client.postData(
      'api/WorkDd/record/workflow',
      token: token,
      body: <String, dynamic>{
        'type': type,
        'startdate': startDate,
        'enddate': endDate,
        'cate': cate,
        'userId': userId,
      },
      timeout: type.isEmpty ? null : _syncTimeout,
    );

    // 服务端返回的是可直接展示的多行文本，空项需要剔除。
    final List<String> entries = <String>[];
    for (final Object? item in attendanceAsList(data)) {
      final String text = attendanceAsString(item);
      if (text.isNotEmpty) entries.add(text);
    }
    return entries;
  }

  @override
  Future<Map<String, List<JbRecord>>> fetchJbInfo({required String token}) async {
    final Object? data = await _client.getData(
      'api/WorkDd/data/jbinfo',
      token: token,
    );
    final Map<String, dynamic>? map = attendanceAsMap(data);
    if (map == null) {
      throw const AttendanceParseException('加班统计数据格式异常');
    }

    return <String, List<JbRecord>>{
      for (final MapEntry<String, dynamic> entry in map.entries)
        entry.key: attendanceAsMapList(entry.value)
            .map(JbRecord.fromJson)
            .toList(growable: false),
    };
  }

  @override
  Future<List<WorkUser>> fetchUsers({required String token}) async {
    final Object? data = await _client.getData(
      'api/WorkDd/user/list',
      token: token,
    );
    return attendanceAsMapList(data)
        .map(WorkUser.fromJson)
        .where((WorkUser user) => user.appUserId.isNotEmpty)
        .toList(growable: false);
  }
}
