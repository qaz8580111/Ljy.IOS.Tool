/// 房贷计算默认参数与校验上限（集中管理，避免散落）。
///
/// 默认值沿用小程序原版：713188.62 元 / 289 个月 / 3.55%。
abstract final class MortgageDefaults {
  static const String total = '713188.62';
  static const String month = '289';
  static const String yearPer = '3.55';

  /// 贷款金额上限：1 亿元。
  static const double maxTotal = 100000000;

  /// 还款月数上限：600 期（50 年）。
  static const int maxMonth = 600;

  /// 年利率上限：24%（司法保护上限参考）。
  static const double maxYearPer = 24;
}
