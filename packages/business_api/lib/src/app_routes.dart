/// 全局 URL 契约：跨模块跳转的唯一合法方式。
///
/// 这里是 App 的“公开深链协议”，宿主路由表与业务模块都必须以此为准。
/// 新增业务时先在这里登记 URL，再在模块内实现页面，最后在
/// `lib/app/bootstrap.dart` 的 modules 列表注册模块实例。
abstract final class AppRoutes {
  /// 工作台（宿主首页），唯一由宿主实现的页面。
  static const String workspace = '/';

  // 业务模块路由登记示例（接入时取消注释并改为自己的前缀）：
  //
  // /// 小说阅读
  // static const String reader = '/reader';
  // static const String readerBookPattern = '/reader/book/:bookId';
  // static String readerBook(String bookId) =>
  //     '$reader/book/${Uri.encodeComponent(bookId)}';
}
