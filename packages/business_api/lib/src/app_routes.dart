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

  /// 个人博客：模块根路径即博客中心。
  static const String blog = '/blog';

  /// 内容列表，`:type` 取值 1 博文 / 2 随笔 / 3 日志。
  static const String blogListPattern = '$blog/list/:type';

  /// 模块内相对路径，宿主拼接模块前缀后得到 [blogListPattern]。
  static const String blogListRelative = '/list/:type';

  /// 内容详情（只读渲染），`:id` 为内容主键。
  static const String blogDetailPattern = '$blog/detail/:type/:id';

  /// 模块内相对路径，宿主拼接模块前缀后得到 [blogDetailPattern]。
  static const String blogDetailRelative = '/detail/:type/:id';

  /// 博文编辑（独立富文本编辑页）。
  static const String blogEditRelative = '/edit/article';

  /// 随笔 / 日志编辑。
  static const String blogNoteEditRelative = '/edit/note';

  /// 分类编辑（博文分类 / 技术分类 / 标签 / 随笔分类）。
  static const String blogTypeEditRelative = '/edit/type';

  /// 构造内容列表深链。
  static String blogList(int type) => '$blog/list/$type';

  /// 构造内容详情深链。
  static String blogDetail(int type, int id) => '$blog/detail/$type/$id';

  /// 构造博文编辑深链，[id] 为空表示新增。
  static String blogEdit({int? id}) =>
      id == null ? '$blog/edit/article' : '$blog/edit/article?id=$id';

  /// 构造随笔 / 日志编辑深链，[id] 为空表示新增。
  static String blogNoteEdit(int type, {int? id}) {
    final String base = '$blog/edit/note?type=$type';
    return id == null ? base : '$base&id=$id';
  }

  /// 构造分类编辑深链，[id] 为空表示新增。
  static String blogTypeEdit(int type, {int? id}) {
    final String base = '$blog/edit/type?type=$type';
    return id == null ? base : '$base&id=$id';
  }

  /// 理财记账：模块根路径即账单首页。
  static const String ledger = '/ledger';

  /// 账单详情，`:id` 为记录主键。
  static const String ledgerDetailPattern = '$ledger/detail/:id';

  /// 模块内相对路径，宿主拼接模块前缀后得到 [ledgerDetailPattern]。
  static const String ledgerDetailRelative = '/detail/:id';

  /// 记一笔 / 编辑账单，新增不带参数，编辑带 `?id=`。
  static const String ledgerEdit = '$ledger/edit';

  /// 模块内相对路径，宿主拼接模块前缀后得到 [ledgerEdit]。
  static const String ledgerEditRelative = '/edit';

  /// 统计图表。
  static const String ledgerChart = '$ledger/chart';

  /// 模块内相对路径，宿主拼接模块前缀后得到 [ledgerChart]。
  static const String ledgerChartRelative = '/chart';

  /// 构造账单详情深链。
  static String ledgerDetail(int id) => '$ledger/detail/$id';

  /// 构造记账深链，[id] 为空表示新增。
  static String ledgerEditor({int? id}) =>
      id == null ? ledgerEdit : '$ledgerEdit?id=$id';

  /// 纪念日：纯本地计算，单页无子路由。
  static const String anniversary = '/anniversary';

  /// 房贷计算：单页工具型业务，无子路由。
  static const String mortgage = '/mortgage';
}
