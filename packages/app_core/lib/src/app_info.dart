/// 宿主 App 的对外版本信息。
///
/// 唯一真源是根 `pubspec.yaml` 的 `version:`，本类只是
/// 编译期常量，避免界面到处写死字符串。`test/app_version_test.dart` 会读取
/// 根 pubspec 与本常量比对，发版时漏改会直接导致测试失败。
///
/// 业务模块的 pubspec 版本属于内部元数据，不参与 App 发布，也不对外展示。
class AppInfo {
  const AppInfo._();

  /// 语义化版本，对应 pubspec 的 `+` 前半段。
  static const String version = '1.1.1';

  /// 构建号，对应 pubspec 的 `+` 后半段。
  static const int buildNumber = 5;

  /// 界面展示用文案
  static const String label = 'v$version';
}
