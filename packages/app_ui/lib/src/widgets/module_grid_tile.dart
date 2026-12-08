import 'package:material_ui/material_ui.dart';

/// 工作台宫格入口：图标 + 单行标题，适用于 4 列宫格。
class ModuleGridTile extends StatelessWidget {
  const ModuleGridTile({
    super.key,
    required this.icon,
    required this.title,
    this.accent = const Color(0xFF2F6BFF),
    this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final Color accent;
  final VoidCallback? onTap;

  /// 图标右上角的状态角标（如「已在应用列表中」或编辑态的 +/−），为 null 时不渲染。
  ///
  /// 角标可以自带 [GestureDetector]：外层预留了 4px 外扩空间，
  /// 保证角标（含透明的点击热区）完整落在命中测试范围内。
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(4),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 25, color: accent),
                ),
              ),
              if (badge != null) Positioned(right: -2, top: -2, child: badge!),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111114),
            ),
          ),
        ],
      ),
    );
  }
}
