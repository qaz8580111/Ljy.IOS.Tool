import 'package:flutter/widgets.dart';

import '../../data/models/reader_chapter.dart';
import 'reader_palette.dart';

/// 目录抽屉：当前章高亮，点击后回调并关闭。
class ReaderChapterDrawer extends StatelessWidget {
  const ReaderChapterDrawer({
    super.key,
    required this.chapters,
    required this.currentIndex,
    required this.palette,
    required this.onSelect,
    required this.onClose,
  });

  final List<ReaderChapter> chapters;
  final int currentIndex;
  final ReaderPalette palette;
  final ValueChanged<int> onSelect;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: ColoredBox(
        color: palette.menuBackground,
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '目录 · 共 ${chapters.length} 章',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: palette.foreground,
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClose,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          '关闭',
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 0.5, color: palette.divider),
              Expanded(
                child: ListView.builder(
                  itemCount: chapters.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ReaderChapter chapter = chapters[index];
                    final bool active = index == currentIndex;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: palette.divider,
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Text(
                          chapter.chapterName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.3,
                            fontWeight:
                                active ? FontWeight.w600 : FontWeight.w400,
                            color: active
                                ? const Color(0xFF2F6BFF)
                                : palette.foreground,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
