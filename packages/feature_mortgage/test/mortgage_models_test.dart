import 'package:feature_mortgage/src/data/models/mortgage_models.dart';
import 'package:feature_mortgage/src/utils/mortgage_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MortgageResult.parse', () {
    test('解析线上纯文本格式（方括号金额）', () {
      final MortgageResult result = MortgageResult.parse('每月还[3674.66]元');
      expect(result.raw, '每月还[3674.66]元');
      expect(result.lines, <String>['每月还[3674.66]元']);
      expect(result.monthly, 3674.66);
    });

    test('金额带千分位也能解析', () {
      expect(MortgageResult.parse('每月还[12,345.67]元').monthly, 12345.67);
    });

    test('多行返回按行拆分且原文保留', () {
      const String raw = '每月还[3674.66]元\n总利息[348888.02]元';
      final MortgageResult result = MortgageResult.parse(raw);
      expect(result.lines.length, 2);
      expect(result.raw.contains('\n'), isTrue);
      expect(result.monthly, 3674.66);
    });

    test('没有方括号时回退到「元」前的金额', () {
      expect(MortgageResult.parse('每月需还 3318.75 元').monthly, 3318.75);
    });

    test('完全无法解析时不猜金额', () {
      final MortgageResult result = MortgageResult.parse('计算成功');
      expect(result.monthly, isNull);
      expect(result.lines, <String>['计算成功']);
    });
  });

  group('mortgageFormatAmount', () {
    test('千分位 + 两位小数', () {
      expect(mortgageFormatAmount(3674.66), '3,674.66');
      expect(mortgageFormatAmount(348888.02), '348,888.02');
      expect(mortgageFormatAmount(12), '12.00');
    });
  });

  group('MortgageRequest 展示文案', () {
    test('输入快照按万 / 期 / 百分比展示', () {
      const MortgageRequest request = MortgageRequest(
        total: 713188.62,
        month: 289,
        yearPer: 3.55,
      );
      expect(request.totalLabel, '71.32 万');
      expect(request.monthLabel, '289 期');
      expect(request.yearPerLabel, '3.55%');
    });

    test('整数利率去掉多余小数', () {
      expect(
        const MortgageRequest(total: 1000, month: 12, yearPer: 4).yearPerLabel,
        '4%',
      );
    });
  });
}
