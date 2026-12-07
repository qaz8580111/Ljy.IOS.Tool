import 'models/reader_book.dart';
import 'models/reader_chapter.dart';

/// 小说阅读接口契约（规格 R2/R3/M4）。
abstract interface class ReaderApi {
  /// 书架：GET /reader/bookshelf
  Future<List<ReaderShelfBook>> fetchShelf({
    required String token,
    int page = 1,
    int pageSize = 200,
  });

  /// 搜索：GET /reader/search
  Future<List<ReaderSearchBook>> searchBooks({
    required String token,
    required String keyword,
  });

  /// 书籍信息：GET /reader/info
  Future<ReaderBookInfo> fetchBookInfo({
    required String token,
    required String bookId,
  });

  /// 章节目录：GET /reader/chapters
  Future<List<ReaderChapter>> fetchChapters({
    required String token,
    required String bookId,
  });

  /// 章节正文：GET /reader/chapter
  Future<ReaderChapterContent> fetchChapter({
    required String token,
    required String bookId,
    required int chapterIndex,
  });
}
