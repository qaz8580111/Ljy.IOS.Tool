import 'package:material_ui/material_ui.dart';

import '../data/models/mortgage_models.dart';
import '../domain/mortgage_repository.dart';
import '../utils/mortgage_defaults.dart';
import '../utils/mortgage_error.dart';

/// 房贷页状态：持有三个输入框、校验、请求与结果。
///
/// 校验放在客户端：服务端在 `yearPer = 0` 时会返回 `NaN`，全 0 参数直接 400，
/// 因此必须在发请求前拦下，避免把脏数据打到线上。
class MortgageController extends ChangeNotifier {
  MortgageController({required this.repository}) {
    total.addListener(_onInputChanged);
    month.addListener(_onInputChanged);
    yearPer.addListener(_onInputChanged);
  }

  final MortgageRepository repository;

  final TextEditingController total = TextEditingController(
    text: MortgageDefaults.total,
  );
  final TextEditingController month = TextEditingController(
    text: MortgageDefaults.month,
  );
  final TextEditingController yearPer = TextEditingController(
    text: MortgageDefaults.yearPer,
  );

  bool loading = false;

  /// 最近一次成功的结果（切换输入不会清空，避免用户误以为结果丢失）。
  MortgageResult? result;

  /// 结果对应的输入快照，用于结果卡回显。
  MortgageRequest? request;

  /// 表单校验错误，展示在表单内。
  String? fieldError;

  @override
  void dispose() {
    total
      ..removeListener(_onInputChanged)
      ..dispose();
    month
      ..removeListener(_onInputChanged)
      ..dispose();
    yearPer
      ..removeListener(_onInputChanged)
      ..dispose();
    super.dispose();
  }

  /// 提交计算；返回非空字符串表示失败提示（由页面用 SnackBar 展示）。
  Future<String?> submit() async {
    if (loading) return null;

    final MortgageRequest? parsed = _validate();
    if (parsed == null) {
      notifyListeners();
      return null;
    }

    fieldError = null;
    loading = true;
    notifyListeners();

    try {
      final MortgageResult value = await repository.calculate(parsed);
      result = value;
      request = parsed;
      return null;
    } on Object catch (error) {
      return mortgageErrorMessage(error);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// 校验并解析输入；失败时写入 [fieldError] 并返回 null。
  MortgageRequest? _validate() {
    final double? totalValue = double.tryParse(total.text.trim());
    final int? monthValue = int.tryParse(month.text.trim());
    final double? yearPerValue = double.tryParse(yearPer.text.trim());

    if (totalValue == null ||
        totalValue <= 0 ||
        totalValue > MortgageDefaults.maxTotal) {
      fieldError = '请输入正确的贷款金额';
      return null;
    }
    if (monthValue == null ||
        monthValue <= 0 ||
        monthValue > MortgageDefaults.maxMonth) {
      fieldError = '还款月数需为正整数';
      return null;
    }
    if (yearPerValue == null ||
        yearPerValue <= 0 ||
        yearPerValue > MortgageDefaults.maxYearPer) {
      fieldError = '请输入正确的年利率';
      return null;
    }
    fieldError = null;
    return MortgageRequest(
      total: totalValue,
      month: monthValue,
      yearPer: yearPerValue,
    );
  }

  void _onInputChanged() {
    if (loading) return;
    if (fieldError != null) {
      fieldError = null;
      notifyListeners();
    }
  }
}
