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

  ScrollController? _controller;
  String? _restoreKey;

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
    _controller?.dispose();
    super.dispose();
  }

  ScrollController _ensureController() {
    final String key =
        '${widget.content.bookId}#${widget.content.chapterIndex}';
    final ScrollController? existing = _controller;
    if (existing != null && _restoreKey == key) return existing;

    existing?.dispose();    final ScrollController created = ScrollController(
      initialScrollOffset: widget.restoreOffset <= 0 ? 0 : widget.restoreOffset,
    );
    _controller = created;
    _restoreKey = key;
    return created;
  }

  void _persistOffset(ScrollController controller) {
    if (!controller.hasClients) return;
    widget.onOffsetChanged(controller.offset);
  }

  @override
  Widget build(BuildContext context) {
    final ScrollController controller = _ensureController();
    final List<String> paragraphs = widget.content.paragraphs;

    return NotificationListener<ScrollEndNotification>(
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
          Center(
            child: Text(
              widget.chapterLabel,
              style: TextStyle(fontSize: 12, color: widget.palette.secondary),
            ),
          ),
          const SizedBox(height: 12),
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
