import 'package:material_ui/material_ui.dart';

/// 工作台宫格入口：图标 + 单行标题，适用于 4 列宫格。
class ModuleGridTile extends StatelessWidget {
  const ModuleGridTile({
    super.key,
    required this.icon,
    required this.title,
    this.accent = const Color(0xFF2F6BFF),
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 25, color: accent),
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
