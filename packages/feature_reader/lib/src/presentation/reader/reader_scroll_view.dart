import 'package:flutter/widgets.dart';

import '../../data/models/reader_chapter.dart';
import '../../data/models/reader_config.dart';
import 'reader_palette.dart';

/// 滚动阅读视图：整章连续排版，滚动结束回写进度，页尾切换章节。
class ReaderScrollView extends StatefulWidget {
  const ReaderScrollView({
    super.key,
    required this.content,
    required this.config,
    required this.palette,
    required this.chapterLabel,
    required this.restoreOffset,
    required this.onOffsetChanged,
    required this.onNextChapter,
    required this.onPreviousChapter,
    required this.hasNextChapter,
    required this.hasPreviousChapter,
  });

  final ReaderChapterContent content;
  final ReaderConfig config;
  final ReaderPalette palette;
  final String chapterLabel;
  final double restoreOffset;
  final ValueChanged<double> onOffsetChanged;
  final Future<bool> Function() onNextChapter;
  final Future<bool> Function() onPreviousChapter;
  final bool hasNextChapter;
  final bool hasPreviousChapter;

  @override
  State<ReaderScrollView> createState() => _ReaderScrollViewState();
}

class _ReaderScrollViewState extends State<ReaderScrollView> {
  static const String _indent = '\u3000\u3000';
  static const double _horizontalPadding = 22;
  static const double _footerHeight = 28;

  ScrollController? _controller;
  String? _restoreKey;

  /// 本章阅读进度（0~1），只驱动底部进度文字，不重建正文。
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);

  TextStyle get _style => readerReadingStyle(widget.config, widget.palette);

  @override
  void didUpdateWidget(covariant ReaderScrollView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool chapterChanged =
        oldWidget.content.bookId != widget.content.bookId ||
        oldWidget.content.chapterIndex != widget.content.chapterIndex;
    if (chapterChanged) {
      _restoreKey = null;
      final ScrollController? old = _controller;
      _controller = null;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    _controller?.dispose();
    super.dispose();
  }

  ScrollController _ensureController() {
    final String key =
        '${widget.content.bookId}#${widget.content.chapterIndex}';
    final ScrollController? existing = _controller;
    if (existing != null && _restoreKey == key) return existing;

    existing?.dispose();
    final ScrollController created = ScrollController(
      initialScrollOffset: widget.restoreOffset <= 0 ? 0 : widget.restoreOffset,
    );
    created.addListener(() => _syncProgress(created));
    _controller = created;
    _restoreKey = key;
    // 首帧布局完成后补一次：恢复阅读位置时进度条要立刻正确。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_controller, created)) _syncProgress(created);
    });
    return created;
  }

  void _syncProgress(ScrollController controller) {
    if (!controller.hasClients) return;
    final double max = controller.position.maxScrollExtent;
    final double value =
        max <= 0 ? 0 : (controller.offset / max).clamp(0.0, 1.0);
    if (_progress.value != value) _progress.value = value;
  }

  void _persistOffset(ScrollController controller) {
    if (!controller.hasClients) return;
    widget.onOffsetChanged(controller.offset);
  }

  @override
  Widget build(BuildContext context) {
    final ScrollController controller = _ensureController();
    final List<String> paragraphs = widget.content.paragraphs;

    // 底部常驻信息栏与上下分页视图保持一致：左侧章节名，右侧本章进度。
    return Column(
      children: <Widget>[
        Expanded(
          child: NotificationListener<ScrollEndNotification>(
            onNotification: (ScrollEndNotification notification) {
              _persistOffset(controller);
              return false;
            },
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 40),
              children: <Widget>[
                for (final String paragraph in paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text('$_indent$paragraph', style: _style),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ChapterButton(
                        label: '上一章',
                        enabled: widget.hasPreviousChapter,
                        palette: widget.palette,
                        onPressed: () async {
                          await widget.onPreviousChapter();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ChapterButton(
                        label: '下一章',
                        enabled: widget.hasNextChapter,
                        palette: widget.palette,
                        onPressed: () async {
                          await widget.onNextChapter();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _buildFooter(),
      ],
    );
  }

  Widget _buildFooter() {
    final TextStyle style = TextStyle(
      fontSize: 12,
      color: widget.palette.secondary,
    );
    return SizedBox(
      height: _footerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                widget.chapterLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            ValueListenableBuilder<double>(
              valueListenable: _progress,
              builder: (BuildContext context, double value, Widget? _) => Text(
                '${(value * 100).round()}%',
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterButton extends StatelessWidget {
  const _ChapterButton({
    required this.label,
    required this.enabled,
    required this.palette,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final ReaderPalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onPressed : null,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.menuBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.divider),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: enabled ? palette.foreground : palette.secondary,
          ),
        ),
      ),
    );
  }
}
