import 'package:material_ui/material_ui.dart';

import '../../data/models/mortgage_models.dart';
import '../../utils/mortgage_format.dart';
import '../../utils/mortgage_theme.dart';

/// 结果卡：大字号月供高亮 + 接口原文完整保留 + 本次输入回显。
class MortgageResultCard extends StatelessWidget {
  const MortgageResultCard({super.key, required this.result, this.request});

  final MortgageResult result;

  /// 本次测算的输入，用于回显；为空时不展示。
  final MortgageRequest? request;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(MortgageSpace.cardPad),
      decoration: BoxDecoration(
        color: MortgageColors.card,
        borderRadius: BorderRadius.circular(MortgageSize.radiusCard),
        boxShadow: MortgageShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  gradient: MortgageColors.primaryGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '计算结果',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MortgageColors.textMain,
                ),
              ),
              const Spacer(),
              const _Tag(text: '等额本息'),
            ],
          ),
          const SizedBox(height: MortgageSpace.gapL),
          if (result.monthly != null) ...<Widget>[
            const Text(
              '每月还款',
              style: TextStyle(fontSize: 12, color: MortgageColors.textHint),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                const Text(
                  '¥',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: MortgageColors.primary,
                  ),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (Rect bounds) =>
                        MortgageColors.primaryGradient.createShader(bounds),
                    child: Text(
                      mortgageFormatAmount(result.monthly!),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFeatures: <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Text(
                  '/ 月',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: MortgageColors.textHint,
                  ),
                ),
              ],
            ),
            const SizedBox(height: MortgageSpace.gapM),
            const Divider(height: 1, color: MortgageColors.divider),
            const SizedBox(height: MortgageSpace.gapM),
          ],
          // 接口原文原样展示：即便返回格式变化，也不会丢信息。
          SelectableText(
            result.raw,
            style: const TextStyle(
              fontSize: 13,
              height: 1.7,
              color: MortgageColors.textSub,
            ),
          ),
          if (request != null) ...<Widget>[
            const SizedBox(height: MortgageSpace.gapL),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _Tag(
                  text: request!.totalLabel,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                _Tag(
                  text: request!.monthLabel,
                  icon: Icons.event_repeat_outlined,
                ),
                _Tag(text: request!.yearPerLabel, icon: Icons.percent_rounded),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MortgageColors.fieldBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 13, color: MortgageColors.textHint),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: MortgageColors.textSub,
            ),
          ),
        ],
      ),
    );
  }
}
