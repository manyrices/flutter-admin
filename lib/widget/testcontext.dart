import 'package:admin/widget/context_menu.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class PopoverPage extends StatefulWidget {
  const PopoverPage({super.key});

  @override
  State<PopoverPage> createState() => _PopoverPageState();
}

class _PopoverPageState extends State<PopoverPage> {
  final popoverController = ShadPopoverController();


  @override
  void dispose() {
    popoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadPopover(
      controller: popoverController,
      padding: const EdgeInsets.all(6),
      child: ShadButton.outline(
        onPressed: popoverController.toggle,
        child: const Text('Open'),
      ),
      popover: (context) => ContextMenu(
        entries: [
          ContextMenuEntry(
            label: '编辑',
            icon: LucideIcons.pencil,
            onPressed: () {
              debugPrint('点击编辑');
              popoverController.hide();
            },
          ),
          ContextMenuEntry(
            label: '复制',
            onPressed: popoverController.hide,
            children: [
              ContextMenuEntry(label: '复制文本', onPressed: () {}),
              ContextMenuEntry(
                label: '复制为 Markdown',
                children: [
                  ContextMenuEntry(label: '包含图片', onPressed: () {}),
                  ContextMenuEntry(label: '不包含图片', onPressed: () {}),
                ],
              ),
            ],
          ),
          ContextMenuEntry(
            label: '删除',
            enabled: false,
            onPressed: popoverController.hide,
          ),
        ],
      ),
    );
  }
}
