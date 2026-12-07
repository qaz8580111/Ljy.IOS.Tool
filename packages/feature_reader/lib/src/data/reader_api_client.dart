import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'reader_exceptions.dart';
import 'reader_json.dart';

/// 真实接口的 HTTP 客户端：统一超时、错误分类与业务 code 校验。
///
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

  Future<Map<String, dynamic>> getJson(
    String path, {
    required String token,
    Map<String, String>? query,
  }) async {
    final Uri uri = _buildUri(path, query);
    try {
      final http.Response response = await _http
          .get(
            uri,
            headers: <String, String>{
              'Accept': 'application/json',
              'token': token,
            },
          )
          .timeout(_timeout);

      if (response.statusCode == 401) {
        throw const ReaderUnauthorizedException();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ReaderNetworkException('服务异常（${response.statusCode}），请稍后重试');
      }

      final Object? decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final Map<String, dynamic>? json = readerAsMap(decoded);
      if (json == null) {
        if (decoded is List) {
          return <String, dynamic>{'data': decoded};
        }
        throw const ReaderParseException('数据格式异常，请稍后重试');
      }

      final int code = readerAsInt(json['code'], fallback: 200);
      if (code == 401) {
        throw const ReaderUnauthorizedException();
      }
      if (code != 0 && code != 200) {
        final String message = readerAsString(
          json['msg'] ?? json['message'],
          fallback: '请求失败（$code）',
        );
        throw ReaderApiException(code, message);
      }
      return json;
    } on ReaderException {
      rethrow;
    } on TimeoutException {
      throw const ReaderNetworkException('网络超时，请检查网络后重试');
    } on http.ClientException {
      throw const ReaderNetworkException('网络连接失败，请检查网络后重试');
    } on FormatException {
      throw const ReaderParseException('数据解析失败，请稍后重试');
    } catch (error) {
      throw ReaderNetworkException('网络异常：$error');
    }
  }

  void close() => _http.close();
}
