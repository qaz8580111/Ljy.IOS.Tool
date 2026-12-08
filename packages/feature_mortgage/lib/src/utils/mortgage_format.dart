/// 金额 / 数字格式化：只服务展示，不参与计算。
library;

/// 千分位 + 两位小数：`3674.66` → `3,674.66`。
String mortgageFormatAmount(double value) =>
    _thousands(value.toStringAsFixed(2));

/// 去掉多余小数：`3.5500` → `3.55`，`4.0` → `4`。
String mortgageTrimZero(double value) {
  final String text = value.toStringAsFixed(4);
  final String trimmed = text
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
  return trimmed.isEmpty ? '0' : trimmed;
}

/// 万元展示：`713188.62` → `71.32 万`。
String mortgageFormatWan(double value) =>
    '${(value / 10000).toStringAsFixed(2)} 万';

String _thousands(String text) {
  final int dot = text.indexOf('.');
  final String intPart = dot < 0 ? text : text.substring(0, dot);
  final String decimals = dot < 0 ? '' : text.substring(dot);

  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buffer.write(',');
    buffer.write(intPart[i]);
  }
  return '$buffer$decimals';
}
