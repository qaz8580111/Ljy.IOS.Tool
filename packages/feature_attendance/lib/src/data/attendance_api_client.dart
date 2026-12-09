import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'attendance_exceptions.dart';
import 'attendance_json.dart';

/// 考勤 HTTP 客户端：统一处理信封结构、错误码与调试日志。
class AttendanceApiClient {
  AttendanceApiClient({
    http.Client? httpClient,
    this.baseUrl = 'https://bk.mnxl.site/',
  }) : _http = httpClient ?? http.Client();

  final http.Client _http;
  final String baseUrl;

  /// 普通查询的超时时间。
  static const Duration _defaultTimeout = Duration(seconds: 60);

  Future<Object?> getData(
    String path, {
    required String token,
  }) async {
    final Uri uri = _buildUri(path);
    final http.Response response = await _send(
      () => _http.get(uri, headers: _headers(token)),
      _defaultTimeout,
    );
    _log(uri, response);
    return _unwrap(response);
  }

  /// [body] 允许传对象数组：部分接口（如删除审批记录）直接以 `List<long>` 作为请求体。
  Future<Object?> postData(
    String path, {
    required String token,
    Object? body,
    Duration? timeout,
  }) async {
    final Uri uri = _buildUri(path);
    final http.Response response = await _send(
      () => _http.post(
        uri,
        headers: <String, String>{
          ..._headers(token),
          'Content-Type': 'application/json',
        },
        body: body == null ? null : jsonEncode(body),
      ),
      timeout ?? _defaultTimeout,
    );
    _log(uri, response);
    return _unwrap(response);
  }

  Uri _buildUri(String path) {
    final Uri base = Uri.parse(baseUrl);
    final String normalized = path.startsWith('/') ? path.substring(1) : path;
    return base.replace(path: '${base.path}$normalized');
  }

  Map<String, String> _headers(String token) => <String, String>{
        'Accept': 'application/json',
        'UserToken': token,
      };

  Future<http.Response> _send(
    Future<http.Response> Function() run,
    Duration timeout,
  ) async {
    try {
      return await run().timeout(timeout);
    } on TimeoutException {
      throw const AttendanceNetworkException('请求超时，请稍后重试');
    } on http.ClientException {
      throw const AttendanceNetworkException('网络请求失败，请检查网络后重试');
    }
  }

  Object? _unwrap(http.Response response) {
    final int status = response.statusCode;
    if (status == 401) throw const AttendanceUnauthorizedException();
    if (status == 404) {
      throw const AttendanceApiException(404, '接口不存在（404），请确认服务端版本');
    }
    if (status < 200 || status >= 300) {
      throw AttendanceApiException(status, '服务异常（$status），请稍后重试');
    }

    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AttendanceParseException('返回数据解析失败');
    }

    final Map<String, dynamic>? envelope = attendanceAsMap(decoded);
    if (envelope == null) {
      throw const AttendanceParseException('返回数据格式异常');
    }

    final int code = attendanceAsInt(envelope['Code'] ?? envelope['code'], fallback: -1);
    final String message =
        attendanceAsString(envelope['Message'] ?? envelope['message']);
    if (code == 200 || code == 0) {
      return envelope['Data'] ?? envelope['data'];
    }
    if (code == 401) throw const AttendanceUnauthorizedException();
    throw AttendanceApiException(code, message.isEmpty ? '请求失败（$code）' : message);
  }

  /// 调试日志：真机 `flutter run` 控制台可看到实际地址与状态码，
  /// 便于区分「路由 404」与「接口 404」。
  void _log(Uri uri, http.Response response) {
    if (!kDebugMode) return;
    final String body = response.body;
    final String preview =
        body.length > 200 ? '${body.substring(0, 200)}…' : body;
    debugPrint(
      '[attendance] ${response.request?.method ?? 'GET'} $uri -> '
      '${response.statusCode} $preview',
    );
  }
}
