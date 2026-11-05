import 'package:admin/api/chat.dart';
import 'package:admin/config/store.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ChatButton extends StatefulWidget {
  const ChatButton({super.key});
  @override
  State<ChatButton> createState() {
    return _ChatButtonState();
  }
}

class _ChatButtonState extends State<ChatButton> {
  late Future<int> unReadCount;
  @override
  void initState() {
    super.initState();
    unReadCount = _loadUnReadCount();
  }

  /// 注意：这里必须同步返回 Future，不能写成 `async` 后再给字段赋值，
  /// 否则 build() 会在 await 恢复之前读到未初始化的 late 字段。
  Future<int> _loadUnReadCount() async {
    final value = await getUnreadCount();
    return value.total;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: unReadCount,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) return _button(context);
          return _badgeWidget(context, snapshot.data ?? 0);
        }
        return _button(context);
      },
    );
  }
}

Widget _badgeWidget(BuildContext context, int count) {
  if (count > 0) {
    return Badge.count(
      offset: Offset(-5, 0),
      count: count,
      maxCount: 99, // 超过 99 时显示 "99+"
      backgroundColor: Colors.red,
      // Badge 内部是 Stack(fit: StackFit.loose)，会把父级传入的 tight 宽度
      // 约束放松成 0..maxWidth，ShadButton 于是按内容宽度收缩，无法像
      // tabList 里其他按钮一样铺满整行。这里重新撑满宽度。
      child: SizedBox(width: double.infinity, child: _button(context)),
    );
  }
  return _button(context);
}

Widget _button(BuildContext context) {
  return ShadResponsiveBuilder(
    builder: (context, breakpoint) {
      if (breakpoint >= ShadTheme.of(context).breakpoints.sm) {
        return _bigButton(context);
      } else {
        return _smallButton(context);
      }
    },
  );
}

Widget _bigButton(BuildContext context) {
  final currentPath = GoRouterState.of(context).uri.path;
  final theme = ShadTheme.of(context);
  final isActive = '/chat' == currentPath;
  return LayoutBuilder(
    builder: (context, constraints) {
      return ShadButton.ghost(
        backgroundColor: isActive ? theme.colorScheme.selection : null,
        onPressed: () {
          final isLarger =
              MediaQuery.sizeOf(context).width >=
              ShadTheme.of(context).breakpoints.lg.value;
          if (isLarger) {
            layoutExpanded.value = !layoutExpanded.value;
          } else {
            context.go('/chat');
          }
        },
        leading: Icon(LucideIcons.messageCircleMore),
        child: constraints.maxWidth > 110 ? Text('消息') : null,
      );
    },
  );
}

Widget _smallButton(BuildContext context) {
  final currentPath = GoRouterState.of(context).uri.path;
  final theme = ShadTheme.of(context);
  final isActive = '/chat' == currentPath;
  return ShadIconButton.ghost(
    hoverBackgroundColor: const Color(0x00000000),
    hoverForegroundColor: theme.colorScheme.foreground,
    onPressed: () => GoRouter.of(context).go('/chat'),
    icon: Icon(
      LucideIcons.messageCircleMore,
      color: isActive
          ? theme.colorScheme.primary
          : theme.colorScheme.mutedForeground,
    ),
  );
}
