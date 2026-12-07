import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'reader_exceptions.dart';
import 'reader_json.dart';

/// 真实接口的 HTTP 客户端。
///
/// 后端约定：`{ "Code": 200, "Message": "...", "Data": ... }`，
/// 鉴权 Header 为 `UserToken`，成功时只把 `Data` 交给上层。
/// 只依赖 `package:http`，不使用 `dart:io`，保证 Web 预览可构建。
class ReaderApiClient {
  ReaderApiClient({
    http.Client? httpClient,
    Uri? baseUri,
    Duration requestTimeout = const Duration(seconds: 15),
  })  : _http = httpClient ?? http.Client(),
        _baseUri = baseUri ?? Uri.parse('https://bk.mnxl.site/'),
        _timeout = requestTimeout;

  final http.Client _http;
  final Uri _baseUri;
  final Duration _timeout;

  Uri _buildUri(String path, Map<String, String>? query) {
    final Uri uri = _baseUri.resolve(path);
    if (query == null || query.isEmpty) return uri;
    return uri.replace(
      queryParameters: <String, String>{...uri.queryParameters, ...query},
    );
  }

  Map<String, String> _headers(String token) => <String, String>{
        'Accept': 'application/json',
        'UserToken': token,
      };

  Future<Object?> getData(
    String path, {
    required String token,
    Map<String, String>? query,
  }) async {
    final Uri uri = _buildUri(path, query);
    final http.Response response = await _send(
      () => _http.get(uri, headers: _headers(token)),
    );
    _log(uri, response);
    return _unwrap(response);
  }

  Future<Object?> postData(
    String path, {
    required String token,
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = _buildUri(path, null);
    final http.Response response = await _send(
      () => _http.post(
        uri,
        headers: <String, String>{
          ..._headers(token),
          'Content-Type': 'application/json',
        },
        body: body == null ? null : jsonEncode(body),
      ),
    );
    _log(uri, response);
    return _unwrap(response);
  }

  /// 调试日志：真机 `flutter run` 控制台会打印实际请求地址与状态码，
  /// 用于快速区分「路由 404」与「接口 404」。
  void _log(Uri uri, http.Response response) {
    if (!kDebugMode) return;
    final String preview = response.body.length > 300
        ? '${response.body.substring(0, 300)}…'
        : response.body;
    debugPrint('[reader] ${response.request?.method ?? 'GET'} $uri -> '
        '${response.statusCode} $preview');
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on TimeoutException {
      throw const ReaderNetworkException('网络超时，请检查网络后重试');
    } on http.ClientException {
      throw const ReaderNetworkException('网络连接失败，请检查网络后重试');
    }
  }

  Object? _unwrap(http.Response response) {
    if (response.statusCode == 401) {
      throw const ReaderUnauthorizedException();
    }
    if (response.statusCode == 404) {
      throw const ReaderNetworkException('接口不存在（404），请确认服务端版本');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ReaderNetworkException('服务异常（${response.statusCode}），请稍后重试');
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ReaderParseException('数据解析失败，请稍后重试');
    }

    final Map<String, dynamic>? json = readerAsMap(decoded);
    if (json == null) {
      if (decoded is List) return decoded;
      throw const ReaderParseException('数据格式异常，请稍后重试');
    }

    final int code = readerAsInt(json['Code'] ?? json['code'], fallback: 200);
    if (code == 401) {
      throw const ReaderUnauthorizedException();
    }
    if (code != 200 && code != 0) {
      final String message = readerAsString(
        json['Message'] ?? json['message'] ?? json['Msg'],
        fallback: '请求失败（$code）',
      );
      throw ReaderApiException(code, message);
    }
    return json.containsKey('Data') ? json['Data'] : json['data'];
  }

  void close() => _http.close();
}
