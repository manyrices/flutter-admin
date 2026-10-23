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
      child: RepaintBoundary(
        child: EmojiList(inputController: inputController),
      ),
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

class EmojiList extends StatelessWidget {
  const EmojiList({super.key, required this.inputController});
  final TextEditingController inputController;
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 8,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: 100,
      itemBuilder: (context, index) {
        return GestureDetector(onTap: () {}, child: Icon(LucideIcons.smile));
      },
    );
  }
}
