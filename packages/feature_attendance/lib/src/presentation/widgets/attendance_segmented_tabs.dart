import 'package:material_ui/material_ui.dart';

/// 三段式 Tab 头：选中项高亮 + 底部 2dp 指示条。
class AttendanceSegmentedTabs extends StatelessWidget {
  const AttendanceSegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  static const Color _primary = Color(0xFF2F6BFF);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double itemWidth = constraints.maxWidth / labels.length;
          return Stack(
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (int i = 0; i < labels.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(i),
                        child: Center(
                          child: Text(
                            labels[i],
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: i == index
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: i == index
                                  ? _primary
                                  : const Color(0xFF5B6270),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                left: itemWidth * index,
                bottom: 0,
                width: itemWidth,
                height: 2,
                child: const ColoredBox(color: _primary),
              ),
            ],
          );
        },
      ),
    );
  }
}
