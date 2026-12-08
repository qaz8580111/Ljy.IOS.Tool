/// 全局 URL 契约：跨模块跳转的唯一合法方式。
///
/// 这里是 App 的“公开深链协议”，宿主路由表与业务模块都必须以此为准。
/// 新增业务时先在这里登记 URL，再在模块内实现页面，最后在
/// `lib/app/bootstrap.dart` 的 modules 列表注册模块实例。
abstract final class AppRoutes {
  /// 工作台（宿主首页），唯一由宿主实现的页面。
  static const String workspace = '/';

  /// 登录页（宿主提供，本地模拟登录）。
  static const String login = '/login';

  /// 小说阅读：模块根路径即书架。
  static const String reader = '/reader';

  /// 书架内搜索。
  static const String readerSearch = '$reader/search';

  /// 阅读器深链模式（含参数占位符）。
  static const String readerBookPattern = '$reader/book/:bookId';

  /// 模块内相对路径：宿主会拼上模块前缀，得到 [readerBookPattern]。
  static const String readerBookRelative = '/book/:bookId';

  /// 构造阅读器深链，[readChapter] 为可选的起始章节下标。
  static String readerBook(String bookId, {int? readChapter}) {
    final String path = '$reader/book/${Uri.encodeComponent(bookId)}';
    return readChapter == null ? path : '$path?readChapter=$readChapter';
  }

  /// 日常考勤：模块根路径即查询页（考勤记录 / 工作流 / 加班统计）。
  static const String attendance = '/attendance';
}
