import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 可展开的多行文本。
///
/// 文本超过 [maxLines] 行时折叠显示，并在下方提供「展开」入口；点击后显示
/// 全文，入口变为「收起」。文本没有超出时不会显示入口，也不额外占用高度。
///
/// 与常见的 `LayoutBuilder` 实现不同，这里额外包了一层 [_ExpandableTextLayout]：
/// `LayoutGrid` 之类的布局会通过 intrinsic 尺寸给 `auto` 轨道定高，而
/// `LayoutBuilder` 不支持返回 intrinsic 尺寸（会直接抛异常），所以由外层用
/// `TextPainter` 自行估算高度，内层再交给 `LayoutBuilder` 做真实布局。
class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 2,
    this.expandText = '展开',
    this.collapseText = '收起',
    this.gap = 2,
  }) : assert(maxLines > 0, 'maxLines 必须大于 0');

  /// 要显示的文本。
  final String text;

  /// 文本样式；为 null 时沿用外层 [DefaultTextStyle]。
  final TextStyle? style;

  /// 折叠状态下最多显示的行数。
  final int maxLines;

  /// 折叠状态下展开入口的文案。
  final String expandText;

  /// 展开状态下收起入口的文案。
  final String collapseText;

  /// 文本与展开入口之间的间距。
  final double gap;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    // 与 Text 内部一致地解析样式：可继承的样式会叠加到 DefaultTextStyle 上。
    final style = widget.style == null || widget.style!.inherit
        ? DefaultTextStyle.of(context).style.merge(widget.style)
        : widget.style!;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    // ShadButton.link 默认就使用 small 文本样式，这里显式传入同一份样式，
    // 让 intrinsic 估算出的入口高度和按钮实际高度保持一致。
    final toggleStyle = ShadTheme.of(context).textTheme.small;

    return _ExpandableTextLayout(
      text: widget.text,
      style: style,
      maxLines: widget.maxLines,
      expanded: _expanded,
      gap: widget.gap,
      expandText: widget.expandText,
      collapseText: widget.collapseText,
      textScaler: textScaler,
      textDirection: textDirection,
      toggleStyle: toggleStyle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final overflow = _textOverflows(
            text: widget.text,
            style: style,
            maxLines: widget.maxLines,
            maxWidth: constraints.maxWidth,
            textScaler: textScaler,
            textDirection: textDirection,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.text,
                style: style,
                textScaler: textScaler,
                textDirection: textDirection,
                maxLines: _expanded ? null : widget.maxLines,
                overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
              ),
              if (overflow) ...[
                SizedBox(height: widget.gap),
                ShadButton.link(
                  // height / padding 归零，让入口贴着文字，而不是按按钮的
                  // 最小尺寸把整行撑高。
                  height: 0,
                  padding: EdgeInsets.zero,
                  textStyle: toggleStyle,
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    style: TextStyle(color: Colors.blueAccent),
                    _expanded ? widget.collapseText : widget.expandText,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// 用 [TextPainter] 按和 [Text] 相同的参数做一次测量。
TextPainter _layoutText({
  required String text,
  required TextStyle style,
  required int? maxLines,
  required double maxWidth,
  required TextScaler textScaler,
  required TextDirection textDirection,
}) {
  return TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: maxLines,
    textDirection: textDirection,
    textScaler: textScaler,
  )..layout(maxWidth: maxWidth);
}

/// 文本在 [maxWidth] 宽度下是否会超过 [maxLines] 行。
bool _textOverflows({
  required String text,
  required TextStyle style,
  required int maxLines,
  required double maxWidth,
  required TextScaler textScaler,
  required TextDirection textDirection,
}) {
  final painter = _layoutText(
    text: text,
    style: style,
    maxLines: maxLines,
    maxWidth: maxWidth,
    textScaler: textScaler,
    textDirection: textDirection,
  );
  final overflow = painter.didExceedMaxLines;
  painter.dispose();
  return overflow;
}

/// 只为 intrinsic 尺寸而存在的包装层，真正的布局仍在 [_ExpandableTextState]
/// 里的 [LayoutBuilder] 中完成。
class _ExpandableTextLayout extends SingleChildRenderObjectWidget {
  const _ExpandableTextLayout({
    required this.text,
    required this.style,
    required this.maxLines,
    required this.expanded,
    required this.gap,
    required this.expandText,
    required this.collapseText,
    required this.textScaler,
    required this.textDirection,
    required this.toggleStyle,
    required super.child,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final bool expanded;
  final double gap;
  final String expandText;
  final String collapseText;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final TextStyle toggleStyle;

  @override
  _RenderExpandableTextLayout createRenderObject(BuildContext context) {
    return _RenderExpandableTextLayout(
      text: text,
      style: style,
      maxLines: maxLines,
      expanded: expanded,
      gap: gap,
      expandText: expandText,
      collapseText: collapseText,
      textScaler: textScaler,
      textDirection: textDirection,
      toggleStyle: toggleStyle,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderExpandableTextLayout renderObject,
  ) {
    renderObject
      ..text = text
      ..style = style
      ..maxLines = maxLines
      ..expanded = expanded
      ..gap = gap
      ..expandText = expandText
      ..collapseText = collapseText
      ..textScaler = textScaler
      ..textDirection = textDirection
      ..toggleStyle = toggleStyle;
  }
}

class _RenderExpandableTextLayout extends RenderProxyBox {
  _RenderExpandableTextLayout({
    required this._text,
    required this._style,
    required this._maxLines,
    required this._expanded,
    required this._gap,
    required this._expandText,
    required this._collapseText,
    required this._textScaler,
    required this._textDirection,
    required this._toggleStyle,
  });

  String _text;
  TextStyle _style;
  int _maxLines;
  bool _expanded;
  double _gap;
  String _expandText;
  String _collapseText;
  TextScaler _textScaler;
  TextDirection _textDirection;
  TextStyle _toggleStyle;

  // 下列取值都会影响 intrinsic 高度，变化时重新布局，让外层 auto 轨道重新定高。
  set text(String value) {
    if (_text == value) return;
    _text = value;
    markNeedsLayout();
  }

  set style(TextStyle value) {
    if (_style == value) return;
    _style = value;
    markNeedsLayout();
  }

  set maxLines(int value) {
    if (_maxLines == value) return;
    _maxLines = value;
    markNeedsLayout();
  }

  set expanded(bool value) {
    if (_expanded == value) return;
    _expanded = value;
    markNeedsLayout();
  }

  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  set expandText(String value) {
    if (_expandText == value) return;
    _expandText = value;
    markNeedsLayout();
  }

  set collapseText(String value) {
    if (_collapseText == value) return;
    _collapseText = value;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  set toggleStyle(TextStyle value) {
    if (_toggleStyle == value) return;
    _toggleStyle = value;
    markNeedsLayout();
  }

  /// 折叠状态下是否会超出 [_maxLines] 行（超出才需要「展开/收起」入口）。
  bool _overflows(double maxWidth) {
    final painter = _layoutText(
      text: _text,
      style: _style,
      maxLines: _maxLines,
      maxWidth: maxWidth,
      textScaler: _textScaler,
      textDirection: _textDirection,
    );
    final overflow = painter.didExceedMaxLines;
    painter.dispose();
    return overflow;
  }

  /// 入口本身只有一行文字：按按钮的文案和样式测量它的行高。
  double _measureToggleHeight() {
    final painter = TextPainter(
      text: TextSpan(
        text: _expanded ? _collapseText : _expandText,
        style: _toggleStyle,
      ),
      textDirection: _textDirection,
      textScaler: _textScaler,
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    // 布局时高度由内容决定，最小值与最大值相同，避免违反 min <= max 的约束。
    return computeMaxIntrinsicHeight(width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    final painter = _layoutText(
      text: _text,
      style: _style,
      maxLines: _expanded ? null : _maxLines,
      maxWidth: width,
      textScaler: _textScaler,
      textDirection: _textDirection,
    );
    final height = painter.height;
    painter.dispose();

    // 入口在折叠和展开状态下都会出现（超出行数时），需要预留它的高度。
    return _overflows(width) ? height + _gap + _measureToggleHeight() : height;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    // 单行排版时的宽度；真实布局会按父级给出的宽度换行。
    final painter = _layoutText(
      text: _text,
      style: _style,
      maxLines: null,
      maxWidth: double.infinity,
      textScaler: _textScaler,
      textDirection: _textDirection,
    );
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return computeMaxIntrinsicWidth(height);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    // 和 LayoutBuilder 一样：实际尺寸依赖布局阶段的结果，无法在 dry layout
    // 中预先计算；debugCannotComputeDryLayout 会把这项检查标记为跳过。
    assert(
      debugCannotComputeDryLayout(
        reason: 'ExpandableText 的高度由 LayoutBuilder 在布局阶段计算。',
      ),
    );
    return Size.zero;
  }
}
