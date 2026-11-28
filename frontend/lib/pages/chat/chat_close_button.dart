import 'package:admin/config/store.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 宽屏下关闭右侧聊天面板的按钮；窄屏由页面自身的返回按钮负责，不显示。
class ChatCloseButton extends StatelessWidget {
  const ChatCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >=
        ShadTheme.of(context).breakpoints.lg.value;
    if (!isWide) return const SizedBox.shrink();

    return ShadIconButton.ghost(
      icon: const Icon(LucideIcons.x),
      onPressed: () => layoutExpanded.value = false,
    );
  }
}
