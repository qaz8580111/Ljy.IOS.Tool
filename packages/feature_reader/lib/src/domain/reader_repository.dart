import '../data/models/reader_book.dart';
import '../data/models/reader_chapter.dart';
import '../data/models/reader_config.dart';
import '../data/models/reader_progress.dart';
import '../data/reader_api.dart';
import '../data/reader_chapter_cache.dart';
import '../data/reader_exceptions.dart';
import '../data/reader_storage.dart';

/// 书架加载结果：`warning` 非空时表示远端刷新失败、当前展示的是本地缓存。
class ReaderShelfResult {
  const ReaderShelfResult({required this.books, this.warning});

  final List<ReaderShelfBook> books;
  final String? warning;
}

/// 阅读领域仓储：对表现层屏蔽接口差异、本地合并与缓存细节。
class ReaderRepository {
  ReaderRepository({
    required this.api,
    required this.storage,
    required this.cache,
  });

  final ReaderApi api;
  final ReaderStorage storage;
  final ReaderChapterCache cache;

  // ---------------------------------------------------------------- 配置

  ReaderConfig readConfig() => storage.readConfig();

  Future<void> saveConfig(ReaderConfig config) => storage.writeConfig(config);

  // ---------------------------------------------------------------- 进度

  ReaderProgress? readProgress(String bookId) => storage.readProgress(bookId);

  Future<void> saveProgress(String bookId, ReaderProgress progress) =>
      storage.writeProgress(bookId, progress);

  // ---------------------------------------------------------------- 书架

  /// 服务端书架 ∪ 本地阅读记录 − 本地隐藏集合。
  ///
  /// 远端失败时优先回落本地缓存；两者都为空才抛出异常。
  Future<ReaderShelfResult> loadShelf({required String token}) async {
    final Set<String> hidden = storage.readHiddenBookIds();
    List<ReaderShelfBook> remote = const <ReaderShelfBook>[];
    String? warning;

    try {
      remote = await api.fetchShelf(token: token);
      await storage.writeShelfCache(remote);
    } on ReaderException catch (error) {
      remote = storage.readShelfCache();
      final List<ReaderShelfBook> opened = storage.readOpenedBooks();
      if (remote.isEmpty && opened.isEmpty) {
        rethrow;
      }
      warning = error.message;
    }

    final Map<String, ReaderShelfBook> merged = <String, ReaderShelfBook>{};
    for (final ReaderShelfBook book in remote) {
      if (hidden.contains(book.bookId)) continue;
      merged[book.bookId] = book;
    }
    for (final ReaderShelfBook opened in storage.readOpenedBooks()) {
      if (hidden.contains(opened.bookId)) continue;
      final ReaderShelfBook? existing = merged[opened.bookId];
      merged[opened.bookId] = existing == null
          ? opened
          : existing.copyWith(
              lastReadChapterIndex: opened.lastReadChapterIndex,
              lastReadChapterName: opened.lastReadChapterName,
              lastReadAt: opened.lastReadAt,
            );
    }

    final List<ReaderShelfBook> books = merged.values.toList()
      ..sort(_sortByRecent);
    return ReaderShelfResult(books: books, warning: warning);
  }

  static int _sortByRecent(ReaderShelfBook a, ReaderShelfBook b) {
    final DateTime epoch = DateTime.fromMillisecondsSinceEpoch(0);
    final int byRead = (b.lastReadAt ?? epoch).compareTo(a.lastReadAt ?? epoch);
    if (byRead != 0) return byRead;
    final int byUpdate = (b.sortTime ?? epoch).compareTo(a.sortTime ?? epoch);
    if (byUpdate != 0) return byUpdate;
    return a.bookName.compareTo(b.bookName);
  }

  /// 记录“打开过”的书籍，重新打开会清除隐藏状态。
  Future<void> markOpened(
    ReaderShelfBook book, {
    int? chapterIndex,
    String? chapterName,
    String? chapterUrl,
  }) async {
    await storage.unhideBook(book.bookId);
    await storage.saveOpenedBook(
      book.copyWith(
        lastReadAt: DateTime.now(),
        lastReadChapterIndex: chapterIndex,
        lastReadChapterName: chapterName,
        lastReadChapterUrl: chapterUrl,
      ),
    );
  }

  /// 本地“打开过”记录，用于补齐深链进入时的书名等信息。
  ReaderShelfBook? readOpenedBook(String bookId) =>
      storage.readOpenedMap()[bookId];

  /// 从书架缓存中查找书籍，用于深链进入时补全书名与服务端阅读位置。
  ReaderShelfBook? findCachedBook(String bookId) {
    for (final ReaderShelfBook book in storage.readShelfCache()) {
      if (book.bookId == bookId) return book;
    }
    return null;
  }

  Future<void> hideBooks(Iterable<String> bookIds) =>
      storage.hideBooks(bookIds);

  Future<void> restoreBook(String bookId) => storage.unhideBook(bookId);

  Set<String> readHiddenBookIds() => storage.readHiddenBookIds();

  // ---------------------------------------------------------------- 搜索

  List<String> readSearchHistory() => storage.readSearchHistory();

  Future<void> addSearchHistory(String keyword) async {
    await storage.addSearchHistory(keyword);
  }

  Future<void> clearSearchHistory() => storage.clearSearchHistory();

  Future<List<ReaderSearchBook>> searchBooks({
    required String token,
    required String keyword,
  }) async {
    final String trimmed = keyword.trim();
    if (trimmed.isEmpty) return const <ReaderSearchBook>[];
    final List<ReaderSearchBook> result = await api.searchBooks(
      token: token,
      keyword: trimmed,
    );
    await storage.addSearchHistory(trimmed);
    return result;
  }

  /// 把搜索结果加入书架。
  ///
  /// 服务端只认 `SourceId` + `BookUrl` 组合，缺一不可。
  Future<void> addBookToShelf({
    required String token,
    required ReaderSearchBook book,
  }) {
    if (!book.canAddToShelf) {
      throw const ReaderParseException('该书籍缺少来源信息，请换一本试试');
    }
    return api.addBookToShelf(
      token: token,
      sourceId: book.sourceId,
      bookUrl: book.bookUrl,
    );
  }

  // ---------------------------------------------------------------- 阅读

  Future<ReaderChaptersResult> loadChapters({
    required String token,
    required String bookId,
  }) =>
      api.fetchChapters(token: token, bookId: bookId);

  /// 章节正文优先读缓存，避免上下章来回切换时重复请求。
  Future<ReaderChapterContent> loadChapter({
    required String token,
    required String bookId,
    required int chapterIndex,
    required String chapterUrl,
  }) async {
    final ReaderChapterContent? cached = cache.read(bookId, chapterIndex);
    if (cached != null) return cached;
    final ReaderChapterContent content = await api.fetchChapter(
      token: token,
      bookId: bookId,
      chapterIndex: chapterIndex,
      chapterUrl: chapterUrl,
    );
    await cache.write(content);
    return content;
  }
}
