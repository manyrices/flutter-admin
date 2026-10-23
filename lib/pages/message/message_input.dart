import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageInput extends StatefulWidget {
  const MessageInput({super.key});

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  late final FocusNode _targetFocusNode;

  @override
  void initState() {
    super.initState();
    _targetFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _targetFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    bool expandEmojiPanel = false;
    return Column(
      mainAxisSize: .min,
      children: [
        ShadInput(
          trailing: Row(
            children: [
              ShadIconButton.ghost(
                icon: Icon(
                  LucideIcons.faceSlightlySmiling,
                  color: colorTheme.mutedForeground,
                ),
                onPressed: () {
                  setState(() {
                    expandEmojiPanel = !expandEmojiPanel;
                    _targetFocusNode.requestFocus();
                  });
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
        EmojiPanel(focusNode: _targetFocusNode, isExpanded: expandEmojiPanel),
      ],
    );
  }
}

class EmojiPanel extends StatelessWidget {
  const EmojiPanel({
    super.key,
    required this.focusNode,
    required this.isExpanded,
  });

  final FocusNode focusNode;
  final bool isExpanded;
  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: focusNode,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
        height: isExpanded? 300: 0,
        child: SizedBox(),
      ),
    );
  }
}
