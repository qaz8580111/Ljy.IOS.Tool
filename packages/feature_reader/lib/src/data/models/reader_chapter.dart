import 'package:flutter/foundation.dart';

import '../reader_json.dart';
import '../reader_text_cleaner.dart';

/// 章节目录条目。
@immutable
class ReaderChapter {
  const ReaderChapter({
    required this.chapterIndex,
    required this.chapterName,
    this.chapterUrl,
    this.isVip = false,
  });

  factory ReaderChapter.fromJson(Map<String, dynamic> json) {
    return ReaderChapter(
      chapterIndex: readerAsInt(json['chapter_index']),
      chapterName: readerAsString(
        json['chapter_name'] ?? json['title'],
        fallback: '未命名章节',
      ),
      chapterUrl: readerAsNullableString(json['chapter_url']),
      isVip: readerAsBool(json['is_vip']),
    );
  }

  final int chapterIndex;
  final String chapterName;
  final String? chapterUrl;
  final bool isVip;
}

/// 章节正文：清洗后的段落列表 + 原始文本（用于分页缓存）。
@immutable
class ReaderChapterContent {
  const ReaderChapterContent({
    required this.bookId,
    required this.chapterIndex,
    required this.chapterName,
    required this.paragraphs,
    required this.rawText,
  });

  factory ReaderChapterContent.fromJson(Map<String, dynamic> json) {
    final String raw = readerAsString(
      json['txt_content'] ?? json['content'] ?? json['text'],
    );
    return ReaderChapterContent(
      bookId: readerAsString(json['book_id']),
      chapterIndex: readerAsInt(json['chapter_index']),
      chapterName: readerAsString(
        json['chapter_name'] ?? json['title'],
        fallback: '未命名章节',
      ),
      paragraphs: ReaderTextCleaner.toParagraphs(raw),
      rawText: raw,
    );
  }

  final String bookId;
  final int chapterIndex;
  final String chapterName;
  final List<String> paragraphs;
  final String rawText;

  String get fullText => paragraphs.join('\n\n');

  int get wordCount {
    int total = 0;
    for (final String paragraph in paragraphs) {
      total += paragraph.replaceAll(RegExp(r'\s'), '').length;
    }
    return total;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'book_id': bookId,
      'chapter_index': chapterIndex,
      'chapter_name': chapterName,
      'txt_content': rawText,
    };
  }
}
