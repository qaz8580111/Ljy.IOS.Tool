import 'dart:convert';

import 'package:feature_mortgage/src/data/mortgage_api_client.dart';
import 'package:feature_mortgage/src/data/mortgage_exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('MortgageApiClient', () {
    test('请求打到已实测的路径，body 字段与接口一致', () async {
      late http.Request captured;
      final MortgageApiClient client = MortgageApiClient(
        client: MockClient((http.Request request) async {
          captured = request;
          return http.Response.bytes(
            utf8.encode('每月还[3674.66]元'),
            200,
            headers: <String, String>{
              'content-type': 'text/plain; charset=utf-8',
            },
          );
        }),
      );

      final String text = await client.postPlain(
        MortgageApiClient.calculatePath,
        body: <String, dynamic>{
          'total': 713188.62,
          'month': 289,
          'yearPer': 3.55,
        },
      );

      expect(text, '每月还[3674.66]元');
      expect(captured.method, 'POST');
      expect(
        captured.url.toString(),
        'https://bk.mnxl.site/api/Tool/calhousemortage',
      );
      // 该接口不需要登录态，不能带 UserToken。
      expect(captured.headers.containsKey('UserToken'), isFalse);
      expect(captured.body, '{"total":713188.62,"month":289,"yearPer":3.55}');
    });

    test('404 给出接口不存在提示', () async {
      final MortgageApiClient client = MortgageApiClient(
        client: MockClient((http.Request request) async {
          return http.Response('not found', 404);
        }),
      );

      expect(
        () => client.postPlain(MortgageApiClient.calculatePath),
        throwsA(isA<MortgageNotFoundException>()),
      );
    });

    test('400 给出参数提示', () async {
      final MortgageApiClient client = MortgageApiClient(
        client: MockClient((http.Request request) async {
          return http.Response('bad request', 400);
        }),
      );

      expect(
        () => client.postPlain(MortgageApiClient.calculatePath),
        throwsA(
          isA<MortgageApiException>().having(
            (MortgageApiException e) => e.message,
            'message',
            contains('参数不正确'),
          ),
        ),
      );
    });

    test('服务端返回 NaN 时按解析失败处理', () async {
      final MortgageApiClient client = MortgageApiClient(
        client: MockClient((http.Request request) async {
          return http.Response.bytes(
            utf8.encode('每月还[NaN]元'),
            200,
            headers: <String, String>{
              'content-type': 'text/plain; charset=utf-8',
            },
          );
        }),
      );

      expect(
        () => client.postPlain(MortgageApiClient.calculatePath),
        throwsA(isA<MortgageParseException>()),
      );
    });

    test('空响应按解析失败处理', () async {
      final MortgageApiClient client = MortgageApiClient(
        client: MockClient((http.Request request) async {
          return http.Response('   ', 200);
        }),
      );

      expect(
        () => client.postPlain(MortgageApiClient.calculatePath),
        throwsA(isA<MortgageParseException>()),
      );
    });
  });
}
