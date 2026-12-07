import 'package:flutter/foundation.dart';

import '../reader_json.dart';

/// 书架条目：服务端书架数据与本地阅读记录合并后的统一模型。
@immutable
class ReaderShelfBook {
  const ReaderShelfBook({
    required this.bookId,
    required this.bookName,
    this.author = '',
    this.noteUrl,
    this.typeId = 0,
    this.updateTime,
    this.lastReadChapterIndex,
    this.lastReadChapterName,
    this.lastReadAt,
  });

  factory ReaderShelfBook.fromJson(Map<String, dynamic> json) {
    return ReaderShelfBook(
      bookId: readerAsString(json['book_id']),
      bookName: readerAsString(json['book_name'], fallback: '未命名'),
      author: readerAsString(json['author']),
      noteUrl: readerAsNullableString(json['note_url']),
      typeId: readerAsInt(json['type_id']),
      updateTime: readerAsNullableString(json['update_time']),
      lastReadChapterIndex:
          json.containsKey('last_read_chapter_index')
              ? readerAsInt(json['last_read_chapter_index'])
              : null,
      lastReadChapterName: readerAsNullableString(json['last_read_chapter_name']),
      lastReadAt: DateTime.tryParse(readerAsString(json['last_read_at'])),
    );
  }

  factory ReaderShelfBook.fromSearch(ReaderSearchBook book) {
    return ReaderShelfBook(
      bookId: book.bookId,
      bookName: book.bookName,
      author: book.author,
      noteUrl: book.noteUrl,
      typeId: book.typeId,
    );
  }

  /// 规格：无封面时统一使用固定占位图。
  static const String fallbackCoverUrl =
      'https://www.mnxl.site/static/img/note_cover.png';

  final String bookId;
  final String bookName;
  final String author;
  final String? noteUrl;
  final int typeId;
  final String? updateTime;
  final int? lastReadChapterIndex;
  final String? lastReadChapterName;
  final DateTime? lastReadAt;

  String get coverUrl =>
      (noteUrl == null || noteUrl!.isEmpty) ? fallbackCoverUrl : noteUrl!;

  DateTime? get sortTime => lastReadAt ?? DateTime.tryParse(updateTime ?? '');

  ReaderShelfBook copyWith({
    String? bookName,
    String? author,
    String? noteUrl,
    int? typeId,
    String? updateTime,
    int? lastReadChapterIndex,
    String? lastReadChapterName,
    DateTime? lastReadAt,
  }) {
    return ReaderShelfBook(
      bookId: bookId,
      bookName: bookName ?? this.bookName,
      author: author ?? this.author,
      noteUrl: noteUrl ?? this.noteUrl,
      typeId: typeId ?? this.typeId,
      updateTime: updateTime ?? this.updateTime,
      lastReadChapterIndex: lastReadChapterIndex ?? this.lastReadChapterIndex,
      lastReadChapterName: lastReadChapterName ?? this.lastReadChapterName,
      lastReadAt: lastReadAt ?? this.lastReadAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'book_id': bookId,
      'book_name': bookName,
      'author': author,
      'note_url': noteUrl,
      'type_id': typeId,
      'update_time': updateTime,
      'last_read_chapter_index': lastReadChapterIndex,
      'last_read_chapter_name': lastReadChapterName,
      'last_read_at': lastReadAt?.toIso8601String(),
    };
  }
}

/// 搜索结果条目。
@immutable
class ReaderSearchBook {
  const ReaderSearchBook({
    required this.bookId,
    required this.bookName,
    this.author = '',
    this.noteUrl,
    this.coverUrl,
    this.typeId = 0,
  });

  factory ReaderSearchBook.fromJson(Map<String, dynamic> json) {
    return ReaderSearchBook(
      bookId: readerAsString(json['book_id']),
      bookName: readerAsString(json['book_name'], fallback: '未命名'),
      author: readerAsString(json['author']),
      noteUrl: readerAsNullableString(json['note_url']),
      coverUrl: readerAsNullableString(json['cover_url']),
      typeId: readerAsInt(json['type_id']),
    );
  }

  final String bookId;
  final String bookName;
  final String author;
  final String? noteUrl;
  final String? coverUrl;
  final int typeId;

  String get displayCoverUrl {
    if (coverUrl != null && coverUrl!.isNotEmpty) return coverUrl!;
    if (noteUrl != null && noteUrl!.isNotEmpty) return noteUrl!;
    return ReaderShelfBook.fallbackCoverUrl;
  }
}

/// 书籍基础信息（用于深链进入阅读器时补齐书名、作者）。
@immutable
class ReaderBookInfo {
  const ReaderBookInfo({
    required this.bookId,
    required this.bookName,
    this.author = '',
    this.noteUrl,
    this.typeId = 0,
  });

  factory ReaderBookInfo.fromJson(Map<String, dynamic> json) {
    return ReaderBookInfo(
      bookId: readerAsString(json['book_id']),
      bookName: readerAsString(json['book_name'], fallback: '未命名'),
      author: readerAsString(json['author']),
      noteUrl: readerAsNullableString(json['note_url']),
      typeId: readerAsInt(json['type_id']),
    );
  }

  final String bookId;
  final String bookName;
  final String author;
  final String? noteUrl;
  final int typeId;
}
