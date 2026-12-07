import 'models/reader_book.dart';
import 'models/reader_chapter.dart';
import 'reader_api.dart';
import 'reader_api_client.dart';
import 'reader_json.dart';

/// 真实接口实现：`https://bk.mnxl.site/reader/*`。
///
/// 后端响应结构允许 `data` / `data.data` / `list` 等包装差异，
/// 这里统一做宽松解析，避免字段层级变化导致整页不可用。
class ReaderApiImpl implements ReaderApi {
  ReaderApiImpl({ReaderApiClient? client})
      : _client = client ?? ReaderApiClient();

  final ReaderApiClient _client;

  static const List<String> _listKeys = <String>[
    'list',
    'books',
    'bookshelf',
    'items',
    'records',
    'chapters',
    'data',
  ];

  @override
  Future<List<ReaderShelfBook>> fetchShelf({
    required String token,
    int page = 1,
    int pageSize = 200,
  }) async {
    final Map<String, dynamic> json = await _client.getJson(
      '/reader/bookshelf',
      token: token,
      query: <String, String>{
        'page': '$page',
        'page_size': '$pageSize',
      },
    );
    return _extractList(json)
        .map(ReaderShelfBook.fromJson)
        .where((ReaderShelfBook book) => book.bookId.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<List<ReaderSearchBook>> searchBooks({
    required String token,
    required String keyword,
  }) async {
    final Map<String, dynamic> json = await _client.getJson(
      '/reader/search',
      token: token,
      query: <String, String>{'keyword': keyword},
    );
    return _extractList(json)
        .map(ReaderSearchBook.fromJson)
        .where((ReaderSearchBook book) => book.bookId.isNotEmpty)
        .toList(growable: false);
  }

  @override
  Future<ReaderBookInfo> fetchBookInfo({
    required String token,
    required String bookId,
  }) async {
    final Map<String, dynamic> json = await _client.getJson(
      '/reader/info',
      token: token,
      query: <String, String>{'book_id': bookId},
    );
    return ReaderBookInfo.fromJson(_unwrapObject(json));
  }

  @override
  Future<List<ReaderChapter>> fetchChapters({
    required String token,
    required String bookId,
  }) async {
    final Map<String, dynamic> json = await _client.getJson(
      '/reader/chapters',
      token: token,
      query: <String, String>{'book_id': bookId},
    );
    return _extractList(json)
        .map(ReaderChapter.fromJson)
        .toList(growable: false);
  }

  @override
  Future<ReaderChapterContent> fetchChapter({
    required String token,
    required String bookId,
    required int chapterIndex,
  }) async {
    final Map<String, dynamic> json = await _client.getJson(
      '/reader/chapter',
      token: token,
      query: <String, String>{
        'book_id': bookId,
        'chapter_index': '$chapterIndex',
      },
    );
    final Map<String, dynamic> data = _unwrapObject(json);
    final ReaderChapterContent content = ReaderChapterContent.fromJson(data);
    return ReaderChapterContent(
      bookId: content.bookId.isEmpty ? bookId : content.bookId,
      chapterIndex: readerAsInt(
        data['chapter_index'],
        fallback: chapterIndex,
      ),
      chapterName: content.chapterName,
      paragraphs: content.paragraphs,
      rawText: content.rawText,
    );
  }

  List<Map<String, dynamic>> _extractList(Map<String, dynamic> json) {
    return readerAsMapList(_findList(json, 0));
  }

  Object? _findList(Object? node, int depth) {
    if (node == null || depth > 4) return null;
    if (node is List) return node;
    final Map<String, dynamic>? map = readerAsMap(node);
    if (map == null) return null;
    for (final String key in _listKeys) {
      final Object? value = map[key];
      if (value is List) return value;
    }
    return _findList(map['data'] ?? map['result'] ?? map['payload'], depth + 1);
  }

  Map<String, dynamic> _unwrapObject(Map<String, dynamic> json) {
    Map<String, dynamic> current = json;
    for (int i = 0; i < 3; i++) {
      final Map<String, dynamic>? next = readerAsMap(current['data']) ??
          readerAsMap(current['result']) ??
          readerAsMap(current['payload']);
      if (next == null) break;
      current = next;
    }
    return current;
  }
}
