import 'package:flutter/foundation.dart';

import '../reader_json.dart';
import 'reader_config.dart';

/// 阅读进度：章节 + 页码 / 滚动偏移，用于跨会话恢复。
@immutable
class ReaderProgress {
  const ReaderProgress({
    required this.chapterIndex,
    required this.updatedAt,
    this.pageIndex = 0,
    this.scrollOffset = 0,
    this.mode = ReaderPageMode.slide,
  });

  factory ReaderProgress.fromJson(Map<String, dynamic> json) {
    return ReaderProgress(
      chapterIndex: readerAsInt(json['chapter_index']),
      pageIndex: readerAsInt(json['page_index']),
      scrollOffset: readerAsDouble(json['scroll_offset']),
      mode: ReaderPageMode.values.firstWhere(
        (ReaderPageMode item) => item.name == json['mode'],
        orElse: () => ReaderPageMode.slide,
      ),
      updatedAt: DateTime.tryParse(readerAsString(json['updated_at'])) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final int chapterIndex;
  final int pageIndex;
  final double scrollOffset;
  final ReaderPageMode mode;
  final DateTime updatedAt;

  ReaderProgress copyWith({
    int? chapterIndex,
    int? pageIndex,
    double? scrollOffset,
    ReaderPageMode? mode,
    DateTime? updatedAt,
  }) {
    return ReaderProgress(
      chapterIndex: chapterIndex ?? this.chapterIndex,
      pageIndex: pageIndex ?? this.pageIndex,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      mode: mode ?? this.mode,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'chapter_index': chapterIndex,
      'page_index': pageIndex,
      'scroll_offset': scrollOffset,
      'mode': mode.name,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
