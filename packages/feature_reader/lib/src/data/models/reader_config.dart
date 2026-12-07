import 'package:flutter/foundation.dart';

import '../reader_json.dart';

/// 阅读翻页模式。
enum ReaderPageMode { slide, scroll }

/// 阅读背景主题。
enum ReaderThemeMode { white, sepia, green, dark }

/// 字体方案：只使用系统自带中文字体，避免引入字体资源与包体积增长。
enum ReaderFontFamily {
  system('系统默认', null, 'system'),
  song('宋体', 'Songti SC', 'song'),
  hei('黑体', 'Heiti SC', 'hei'),
  kai('楷体', 'Kaiti SC', 'kai');

  const ReaderFontFamily(this.label, this.fontFamily, this.key);

  final String label;
  final String? fontFamily;
  final String key;

  static ReaderFontFamily fromKey(String? key) {
    return values.firstWhere(
      (ReaderFontFamily item) => item.key == key,
      orElse: () => ReaderFontFamily.system,
    );
  }
}

/// 阅读配置（本地持久化）。
@immutable
class ReaderConfig {
  const ReaderConfig({
    this.fontSize = 19,
    this.lineHeight = 1.8,
    this.pageMode = ReaderPageMode.slide,
    this.theme = ReaderThemeMode.white,
    this.fontFamily = ReaderFontFamily.system,
  });

  factory ReaderConfig.fromJson(Map<String, dynamic> json) {
    return const ReaderConfig().copyWith(
      fontSize: readerAsDouble(json['font_size'], fallback: 19),
      lineHeight: readerAsDouble(json['line_height'], fallback: 1.8),
      pageMode: ReaderPageMode.values.firstWhere(
        (ReaderPageMode mode) => mode.name == json['page_mode'],
        orElse: () => ReaderPageMode.slide,
      ),
      theme: ReaderThemeMode.values.firstWhere(
        (ReaderThemeMode mode) => mode.name == json['theme'],
        orElse: () => ReaderThemeMode.white,
      ),
      fontFamily: ReaderFontFamily.fromKey(readerAsNullableString(json['font_family'])),
    ).normalized();
  }

  static const double minFontSize = 16;
  static const double maxFontSize = 24;
  static const double minLineHeight = 1.4;
  static const double maxLineHeight = 2.2;

  final double fontSize;
  final double lineHeight;
  final ReaderPageMode pageMode;
  final ReaderThemeMode theme;
  final ReaderFontFamily fontFamily;

  ReaderConfig copyWith({
    double? fontSize,
    double? lineHeight,
    ReaderPageMode? pageMode,
    ReaderThemeMode? theme,
    ReaderFontFamily? fontFamily,
  }) {
    return ReaderConfig(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      pageMode: pageMode ?? this.pageMode,
      theme: theme ?? this.theme,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  ReaderConfig normalized() {
    return copyWith(
      fontSize: fontSize.clamp(minFontSize, maxFontSize).toDouble(),
      lineHeight: lineHeight.clamp(minLineHeight, maxLineHeight).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'font_size': fontSize,
      'line_height': lineHeight,
      'page_mode': pageMode.name,
      'theme': theme.name,
      'font_family': fontFamily.key,
    };
  }
}
