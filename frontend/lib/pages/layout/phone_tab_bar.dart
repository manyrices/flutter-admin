import 'package:admin/config/config.dart';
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
                  hoverBackgroundColor: const Color(0x00000000),
                  hoverForegroundColor: theme.colorScheme.foreground,
                  onPressed: () => GoRouter.of(context).go(item.link),
                  icon: Icon(
                    item.icon,
                    color: isActive
                        ? theme.colorScheme.primary
                        : theme.colorScheme.mutedForeground,
                  ),
                );
              } 
              return customButton;
            },
          ),
        ),
    ],
  );
}