import 'package:admin/config/config.dart';
import 'package:admin/widget/theme_toggle.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget phoneTabBar() {
  return Row(
    // crossAxisAlignment: .stretch,
    children: [
      for (final item in tabList)
        Expanded(
          child: Builder(
            builder: (context) {
              final theme = ShadTheme.of(context);
              final currentPath = GoRouterState.of(context).uri.path;
              final isActive = item.link == currentPath;
              final customButton = item.customButton;
              if (customButton == null) {
                return ShadIconButton.ghost(
                  padding: EdgeInsets.zero,
                  hoverBackgroundColor: const Color(0x00000000),
                  hoverForegroundColor: theme.colorScheme.foreground,
                  onPressed: () => GoRouter.of(context).go(item.link),
                  icon: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive
                          ? theme.colorScheme.selection
                          : const Color(0x00000000),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.icon,
                      size: 20,
                      color: isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.mutedForeground,
                    ),
                  ),
                );
              }
              return customButton;
            },
          ),
        ),
      // 手机端没有侧栏快捷菜单，把明暗切换固定放在导航栏右侧
      Padding(
        padding: const EdgeInsets.only(right: 8, left: 4),
        child: Center(child: ThemeToggle(compact: true)),
      ),
    ],
  );
}