import 'models/reader_book.dart';
import 'models/reader_chapter.dart';

/// 小说阅读接口契约，对应服务端 `api/AppBk/*`。
abstract interface class ReaderApi {
  /// 书架：`GET api/AppBk/GetBookShelfList?userToken=`
  Future<List<ReaderShelfBook>> fetchShelf({required String token});

  /// 搜索：`GET api/AppBk/SearchBooks?bookTitle=`
  Future<List<ReaderSearchBook>> searchBooks({
    required String token,
    required String keyword,
  });

  /// 加入书架：`POST api/AppBk/AddBookToShelf`
  ///
  /// 实测 body 必须为 `{UserToken, SourceId, BookUrl}`，
  /// 传 `WebsiteId/BookId` 会被拒绝（SourceId 与 BookUrl 不能为空）。
  Future<void> addBookToShelf({
    required String token,
    required int sourceId,
    required String bookUrl,
  });

  /// 目录：`GET api/AppBk/GetBookChapters?bookShelfId=`
  Future<ReaderChaptersResult> fetchChapters({
    required String token,
    required String bookId,
  });

  /// 正文：`GET api/AppBk/GetChapterContent?bookShelfId=&chapterUrl=`
  Future<ReaderChapterContent> fetchChapter({
    required String token,
    required String bookId,
    required int chapterIndex,
    required String chapterUrl,
  });
}
