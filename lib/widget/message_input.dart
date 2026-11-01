import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const double _panelHeight = 300;
const Duration _panelDuration = Duration(milliseconds: 220);

/// 发送回调。
///
/// [text] 为输入框原始内容；发送成功后调用 [clearInput] 清空输入框，
/// 失败时不要调用，方便用户直接重试。
typedef MessageSendCallback = void Function(String text, VoidCallback clearInput);

/// 通用消息输入框：输入框 + 表情面板。
///
/// 不依赖具体业务数据源，聊天、直播等场景通过 [onSend] 自行接入：
/// ```dart
/// MessageInput(
///   onSend: (text, clear) => ChatData.instance.sendMessage(text, clear),
///   sendEnabled: ChatData.instance.isReady,
/// )
/// ```
class MessageInput extends StatefulWidget {
  const MessageInput({
    super.key,
    required this.onSend,
    this.sendEnabled,
    this.placeholder = '发送消息',
    this.controller,
  });

  /// 发送回调，输入框回车与发送按钮都会调用它。
  final MessageSendCallback onSend;

  /// 发送按钮是否可用；为 null 时始终可用（仍会拦截空内容）。
  final ValueListenable<bool>? sendEnabled;

  final String placeholder;

  /// 外部控制器；为 null 时组件内部自行创建并负责销毁。
  final TextEditingController? controller;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final FocusNode _inputFocusNode = FocusNode();
  final FocusNode _panelFocusNode = FocusNode();
  final ValueNotifier<bool> _isExpanded = ValueNotifier(false);

  TextEditingController? _ownedController;

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void didUpdateWidget(covariant MessageInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 外部接管或更换控制器后，销毁组件自己创建的那个
    if (widget.controller != oldWidget.controller &&
        oldWidget.controller == null) {
      _ownedController?.dispose();
      _ownedController = null;
    }
  }

  @override
  void dispose() {
    _inputFocusNode.dispose();
    _panelFocusNode.dispose();
    _isExpanded.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  void _toggleEmojiPanel() {
    final expand = !_isExpanded.value;
    _isExpanded.value = expand;
    // 展开时把焦点交给面板（收起软键盘）；收起时还给输入框（重新弹出软键盘）
    (expand ? _panelFocusNode : _inputFocusNode).requestFocus();
  }

  void _send(TextEditingController controller) {
    final text = controller.text;
    // 与数据层保持同样的前置检查，空内容或未就绪时不触发发送
    if (text.trim().isEmpty || !(widget.sendEnabled?.value ?? true)) return;
    widget.onSend(text, controller.clear);
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    final controller = _controller;

    return Column(
      mainAxisSize: .min,
      children: [
        ShadInput(
          controller: controller,
          focusNode: _inputFocusNode,
          onSubmitted: (_) => _send(controller),
          trailing: Row(
            children: [
              ShadIconButton.ghost(
                icon: Icon(
                  LucideIcons.faceSlightlySmiling,
                  color: colorTheme.mutedForeground,
                ),
                onPressed: _toggleEmojiPanel,
              ),
              _buildSendButton(colorTheme, controller),
            ],
          ),
          placeholder: Text(widget.placeholder),
          decoration: ShadDecoration(
            color: colorTheme.background,
            border: null,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _isExpanded,
          builder: (context, expanded, _) {
            return _EmojiPanel(
              focusNode: _panelFocusNode,
              expanded: expanded,
              onCollapse: () => _isExpanded.value = false,
              onSend: widget.onSend,
              sendEnabled: widget.sendEnabled,
              inputController: controller,
            );
          },
        ),
      ],
    );
  }

  /// 输入内容与就绪状态共同决定按钮是否可用
  Widget _buildSendButton(
    ShadColorScheme colorTheme,
    TextEditingController controller,
  ) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        Widget buildButton(bool ready) => ShadIconButton.ghost(
          enabled: ready && hasText,
          icon: Icon(
            LucideIcons.sendHorizontal,
            color: colorTheme.mutedForeground,
          ),
          onPressed: () => _send(controller),
        );

        final sendEnabled = widget.sendEnabled;
        if (sendEnabled == null) return buildButton(true);
        return ValueListenableBuilder<bool>(
          valueListenable: sendEnabled,
          builder: (context, ready, _) => buildButton(ready),
        );
      },
    );
  }
}

class _EmojiPanel extends StatelessWidget {
  const _EmojiPanel({
    required this.focusNode,
    required this.expanded,
    required this.onCollapse,
    required this.onSend,
    required this.sendEnabled,
    required this.inputController,
  });

  final FocusNode focusNode;
  final bool expanded;
  final VoidCallback onCollapse;
  final MessageSendCallback onSend;
  final ValueListenable<bool>? sendEnabled;
  final TextEditingController inputController;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedContainer(
        duration: _panelDuration,
        curve: Curves.easeOutCubic,
        height: expanded ? _panelHeight : 0,
        child: !expanded
            ? const SizedBox.shrink()
            : OverflowBox(
                alignment: Alignment.topCenter,
                // 关键：给子级固定约束，动画期间 Grid 不再重排
                minHeight: _panelHeight,
                maxHeight: _panelHeight,
                child: Focus(
                  focusNode: focusNode,
                  onFocusChange: (value) {
                    if (!value) onCollapse();
                  },
                  child: RepaintBoundary(
                    child: _EmojiGrid(
                      controller: inputController,
                      onCollapse: onCollapse,
                      onSend: onSend,
                      sendEnabled: sendEnabled,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid({
    required this.controller,
    required this.onCollapse,
    required this.onSend,
    required this.sendEnabled,
  });

  final VoidCallback onCollapse;
  final MessageSendCallback onSend;
  final ValueListenable<bool>? sendEnabled;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return Stack(
      alignment: .center,
      children: [
        GridView.builder(
          // 避免和页面里其他滚动视图争用 PrimaryScrollController
          primary: false,
          // 底部留出操作条的高度，避免遮住最后一排表情
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 56),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemCount: _emojis.length,
          itemBuilder: (context, index) {
            final emoji = _emojis[index];
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => controller.insertAtCursor(emoji),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
            );
          },
        ),
        Positioned.directional(
          bottom: 10,
          end: 10,
          textDirection: TextDirection.ltr,
          child: Container(
            decoration: BoxDecoration(
              color: colorTheme.secondary,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(2),
            child: Row(
              mainAxisSize: .min,
              children: [
                ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.delete, size: 28),
                  onPressed: () => controller.deleteBackward(),
                ),
                const SizedBox(width: 2),
                ValueListenableBuilder(
                  valueListenable: sendEnabled ?? _alwaysReady,
                  builder: (context, value, child) {
                    return ShadIconButton.ghost(
                      enabled: value,
                      icon: const Icon(LucideIcons.sendHorizontal),
                      onPressed: () {
                        onSend(controller.text, () {
                          onCollapse();
                          controller.clear();
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// [sendEnabled] 为 null 时的占位通知源，避免在两处重复判断
final ValueNotifier<bool> _alwaysReady = ValueNotifier(true);

extension on TextEditingController {
  /// 删除光标前的一个字素簇（代理对、组合 emoji 整体算一个）；
  /// 有选区时删除选区内容。
  void deleteBackward() {
    final selection = this.selection;
    final text = this.text;

    // 光标无效时退化为删除末尾
    if (!selection.isValid) {
      if (text.isEmpty) return;
      final newText = text.characters.skipLast(1).toString();
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      );
      return;
    }

    final start = selection.start;
    final end = selection.end;

    if (start != end) {
      final newText = text.replaceRange(start, end, '');
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start),
      );
      return;
    }

    if (start == 0) return;

    final deletedLength = text.substring(0, start).characters.last.length;
    final newText = text.replaceRange(start - deletedLength, start, '');
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start - deletedLength),
    );
  }

  /// 在光标处插入文本（有选区时替换选区）。
  void insertAtCursor(String textToInsert) {
    final text = this.text;
    final selection = this.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;

    final newText = text.replaceRange(start, end, textToInsert);
    value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + textToInsert.length),
    );
  }
}

// dart format off
const List<String> _emojis = [
  '😀', '😁', '😂', '🤣', '😃', '😄', '😅', '😆',
  '😉', '😊', '😋', '😎', '😍', '😘', '🥰', '😗',
  '😙', '🥲', '😚', '🙂', '🤗', '🤩', '🤔', '🤨',
  '😐', '😑', '😶', '🙄', '😏', '😣', '😥', '😮',
  '🤐', '😯', '😪', '😫', '🥱', '😴', '😌', '😛',
  '😜', '😝', '🤤', '😒', '😓', '😔', '😕', '🙃',
  '😲', '🙁', '😖', '😞', '😟', '😤', '😢', '😭',
  '😦', '😧', '😨', '😩', '🤯', '😬', '😰', '😱',
  '🥵', '🥶', '😳', '🤪', '😵', '🥴', '😠', '😡',
  '🤬', '😷', '🤒', '🤕', '🤢', '🤮', '🤧', '😇',
  '🥳', '🥺', '🤠', '🤡', '🤫', '🤭', '🧐', '🤓',
  '👻', '💀', '👽', '🤖', '💩', '👍', '👎', '👏',
  '🙏', '💪', '❤️', '🧡', '💛', '💚', '💙', '💜',
  '🔥', '✨', '🎉', '🎊', '🎁', '🌹', '🌸', '🌟',
  '🍔', '🍟', '🍕', '🍜', '🍣', '🍰', '🍺', '☕',
  '⚽', '🏀', '🎮', '🎵', '✈️', '🚗', '📱', '💻',
];
// dart format on
