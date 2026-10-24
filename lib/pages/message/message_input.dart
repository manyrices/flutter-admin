import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageInput extends StatefulWidget {
  const MessageInput({super.key});

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  late final FocusNode _targetFocusNode;
  final ValueNotifier<bool> isExpanded = ValueNotifier(false);
  final inputController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _targetFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _targetFocusNode.dispose();
    isExpanded.dispose();
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return Column(
      mainAxisSize: .min,
      children: [
        ShadInput(
          controller: inputController,
          trailing: Row(
            children: [
              ShadIconButton.ghost(
                icon: Icon(
                  LucideIcons.faceSlightlySmiling,
                  color: colorTheme.mutedForeground,
                ),
                onPressed: () {
                  if (!isExpanded.value) {
                    isExpanded.value = true;
                  }
                  _targetFocusNode.requestFocus();
                },
              ),
              ShadIconButton.ghost(
                icon: Icon(
                  LucideIcons.sendHorizontal,
                  color: colorTheme.mutedForeground,
                ),
                onPressed: () {
                  print('123321');
                },
              ),
            ],
          ),
          placeholder: const Text('发送消息'),
          decoration: ShadDecoration(
            color: colorTheme.background,
            border: null,
          ),
        ),
        EmojiPanel(
          focusNode: _targetFocusNode,
          isExpanded: isExpanded,
          inputController: inputController,
        ),
      ],
    );
  }
}

class EmojiPanel extends StatelessWidget {
  const EmojiPanel({
    super.key,
    required this.focusNode,
    required this.isExpanded,
    required this.inputController,
  });
  final FocusNode focusNode;
  final TextEditingController inputController;
  final ValueNotifier<bool> isExpanded;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isExpanded,
      // 内容只构建一次，不参与动画重建
      child: RepaintBoundary(child: emojiList(inputController)),
      builder: (context, expanded, child) {
        return ClipRect(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: expanded ? 300 : 0,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              // 关键：给子级固定约束，动画期间 Grid 不再重排
              minHeight: 300,
              maxHeight: 300,
              child: Focus(
                focusNode: focusNode,
                onFocusChange: (value) {
                  if (!value) isExpanded.value = false;
                },
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }
}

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

Widget emojiList(TextEditingController inputController) {
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Stack(
        alignment: .center,
        children: [
          GridView.builder(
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
                onTap: () {
                  insertTextAtCursor(inputController, emoji);
                },
                child: Text(emoji),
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
              padding: EdgeInsets.all(2),
              child: Row(
                mainAxisSize: .min,
                children: [
                  ShadIconButton.ghost(
                    icon: Icon(LucideIcons.delete, size: 28),
                    onPressed: () {
                      backspace(inputController);
                    },
                  ),
                  SizedBox(width: 2),
                  ShadIconButton.ghost(icon: Icon(LucideIcons.sendHorizontal)),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}


void backspace(TextEditingController controller) {
  final text = controller.text;
  if (text.isEmpty) return;

  // 直接砍掉最后 1 个“字素簇”
  final newText = text.characters.skipLast(1).toString();
  
  controller.value = TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: newText.length),
  );
}

void insertTextAtCursor(TextEditingController controller, String textToInsert) {
  final text = controller.text;
  final selection = controller.selection;
  
  // 如果没有焦点或光标无效，默认插到末尾
  if (!selection.isValid) {
    final newText = text + textToInsert;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
    return;
  }

  final start = selection.start;
  final end = selection.end;

  // 使用 replaceRange 替换选中的文本（或者在没有选中时直接插入）
  // 注意：这里的 start 和 end 是 UTF-16 的 offset
  final newText = text.replaceRange(start, end, textToInsert);
  
  // 新的光标位置 = 起点 + 插入内容的 UTF-16 长度
  final newOffset = start + textToInsert.length;

  controller.value = TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: newOffset),
  );
}