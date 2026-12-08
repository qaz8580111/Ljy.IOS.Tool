/// 房贷计算请求：字段名与接口完全一致（`total` / `month` / `yearPer`）。
class MortgageRequest {
  const MortgageRequest({
    required this.total,
    required this.month,
    required this.yearPer,
  });

  /// 贷款总额（元）。
  final double total;

  /// 贷款期数（月）。
  final int month;

  /// 年利率（百分数，如 3.55 表示 3.55%）。
  final double yearPer;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'total': total,
    'month': month,
    'yearPer': yearPer,
  };

  /// 表单快照：用于结果卡上回显本次测算的输入。
  String get totalLabel => total >= 10000
      ? '${(total / 10000).toStringAsFixed(2)} 万'
      : '${total.toStringAsFixed(2)} 元';

  String get monthLabel => '$month 期';

  String get yearPerLabel => '${_trimZero(yearPer)}%';

  static String _trimZero(double value) {
    final String text = value.toStringAsFixed(4);
    return text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
}

/// 房贷计算结果。
///
/// 接口返回纯文本（如 `每月还[3674.66]元`），因此：
/// - [raw] 原样保留，保证任何格式都能完整展示；
/// - [monthly] 从方括号或「xx元」中解析出的月供，供大字号高亮；
/// - 解析不到时 [monthly] 为 null，只展示 [raw]。
class MortgageResult {
  const MortgageResult({required this.raw, required this.lines, this.monthly});

  final String raw;
  final List<String> lines;
  final double? monthly;

  factory MortgageResult.parse(String raw) {
    final String text = raw.trim();
    final List<String> lines = text
        .split(RegExp(r'\r?\n'))
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);

    return MortgageResult(
      raw: text,
      lines: lines,
      monthly: _parseMonthly(text),
    );
  }

  /// 优先取方括号内的金额（当前线上格式），否则取第一个「xx元」。
  static double? _parseMonthly(String text) {
    final RegExpMatch? bracket = RegExp(
      r'\[\s*([0-9][0-9,]*(?:\.[0-9]+)?)\s*\]',
    ).firstMatch(text);
    if (bracket != null) {
      return double.tryParse(bracket.group(1)!.replaceAll(',', ''));
    }

    final RegExpMatch? yuan = RegExp(r'([0-9][0-9,]*(?:\.[0-9]+)?)\s*元')
        .firstMatch(text);
    if (yuan != null) {
      return double.tryParse(yuan.group(1)!.replaceAll(',', ''));
    }
    return null;
  }
}
