import 'package:admin/pages/chat/chat_data.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const double _panelHeight = 300;
const Duration _panelDuration = Duration(milliseconds: 220);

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

class MessageInput extends StatefulWidget {
  const MessageInput({super.key});

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final FocusNode _inputFocusNode = FocusNode();
  final FocusNode _panelFocusNode = FocusNode();
  final ValueNotifier<bool> _isExpanded = ValueNotifier(false);
  final TextEditingController _inputController = TextEditingController();
  final chatData = ChatData.instance;
  @override
  void dispose() {
    _inputFocusNode.dispose();
    _panelFocusNode.dispose();
    _isExpanded.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _toggleEmojiPanel() {
    final expand = !_isExpanded.value;
    _isExpanded.value = expand;
    // 展开时把焦点交给面板（收起软键盘）；收起时还给输入框（重新弹出软键盘）
    (expand ? _panelFocusNode : _inputFocusNode).requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    
    return Column(
      mainAxisSize: .min,
      children: [
        ShadInput(
          controller: _inputController,
          focusNode: _inputFocusNode,
          onSubmitted: (value) {
            chatData.sendTextMessage(value, ()=> _inputController.clear());
          },
          trailing: Row(
            children: [
              ShadIconButton.ghost(
                icon: Icon(
                  LucideIcons.faceSlightlySmiling,
                  color: colorTheme.mutedForeground,
                ),
                onPressed: _toggleEmojiPanel,
              ),
              ValueListenableBuilder(
                valueListenable: chatData.isReady,
                builder: (context, value, child) {
                  return ShadIconButton.ghost(
                    enabled: value,
                    icon: Icon(
                      LucideIcons.sendHorizontal,
                      color: colorTheme.mutedForeground,
                    ),
                    onPressed: () {
                      chatData.sendTextMessage(_inputController.text, ()=> _inputController.clear());
                    },
                  );
                }
              ),
            ],
          ),
          placeholder: const Text('发送消息'),
          decoration: ShadDecoration(
            color: colorTheme.background,
            border: null,
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _isExpanded,
          builder: (context, expanded, _) {
            return EmojiPanel(
              focusNode: _panelFocusNode,
              expanded: expanded,
              onCollapse: () => _isExpanded.value = false,
              inputController: _inputController,
            );
          },
        ),
      ],
    );
  }
}

class EmojiPanel extends StatelessWidget {
  const EmojiPanel({
    super.key,
    required this.focusNode,
    required this.expanded,
    required this.onCollapse,
    required this.inputController,
  });

  final FocusNode focusNode;
  final bool expanded;
  final VoidCallback onCollapse;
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
                    child: _EmojiGrid(controller: inputController, onCollapse :onCollapse),
                  ),
                ),
              ),
      ),
    );
  }
}

class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid({required this.controller, required this.onCollapse});
  final VoidCallback onCollapse;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    final chatData = ChatData.instance;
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
                  valueListenable: chatData.isReady,
                  builder: (context, value, child) {
                    return ShadIconButton.ghost(
                      icon: const Icon(LucideIcons.sendHorizontal),
                      onPressed: () {
                        chatData.sendTextMessage(controller.text, () {
                          onCollapse();
                          controller.clear();
                        });
                      },
                    );
                  }
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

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
