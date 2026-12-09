import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// 守卫：`AppInfo` 常量必须与根 `pubspec.yaml` 的 `version:` 一致。
///
/// 发版时只改 pubspec，若忘记同步常量，本测试会失败，避免首页版本号漂移。
void main() {
  test('AppInfo 与根 pubspec 版本保持一致', () {
    final File file = File('pubspec.yaml');
    expect(file.existsSync(), isTrue, reason: '请在项目根目录运行测试');

    final String line = file
        .readAsLinesSync()
        .map((String value) => value.trim())
        .firstWhere(
          (String value) => value.startsWith('version:'),
          orElse: () => '',
        );
    expect(line, isNotEmpty, reason: 'pubspec.yaml 缺少 version 字段');

    final String raw = line.substring('version:'.length).trim();
    final List<String> parts = raw.split('+');
    expect(parts.length, 2, reason: '版本需形如 1.0.1+2');

    expect(AppInfo.version, parts.first);
    expect(AppInfo.buildNumber, int.parse(parts[1]));
  });
}
