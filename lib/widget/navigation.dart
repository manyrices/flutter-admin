import 'package:admin/config/config.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget PhoneTabBar() {
  return Row(
    crossAxisAlignment: .stretch,
    children: [
      for (final item in TabList)
        Expanded(
          child: Builder(
            builder: (context) {
              final theme = ShadTheme.of(context);
              final currentPath = GoRouterState.of(context).uri.path;
              final isActive = item.link == currentPath;
              return ShadIconButton.ghost(
                hoverBackgroundColor: const Color(0x00000000),
                hoverForegroundColor: theme.colorScheme.foreground,
                onPressed: () => context.go(item.link),
                icon: Icon(
                  item.icon,
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.mutedForeground,
                ),
              );
            },
          ),
        ),
    ],
  );
}

class HeaderNav extends StatefulWidget {
  @override
  State<HeaderNav> createState() => _HeaderNav();
}

class _HeaderNav extends State<HeaderNav> {
  bool isBig = false;
  int selectIndex = 0;
  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in HeadNavList.asMap().entries)
            GestureDetector(
              onTap: () {
                setState(() {
                  selectIndex = item.key;
                  context.go(item.value.link);
                });
              },
              child: Container(
                color: const Color(0x00000000), //设置背景颜色，不然导致点击穿透，没有效果
                height: double.infinity,
                width: 80,
                alignment: Alignment.center,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 100),
                  style: TextStyle(
                    fontSize: selectIndex == item.key ? 22 : 18,
                    color: selectIndex == item.key
                        ? theme.colorScheme.foreground
                        : theme.colorScheme.mutedForeground,
                  ),
                  child: Text(item.value.name, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget LeftNav() {
  return Column(
    crossAxisAlignment: .stretch,
    children: [
      Builder(
        builder: (context) {
          return Container(
            padding: EdgeInsets.only(top: 20, bottom: 20),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: .center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5), //圆角
                  child: Image.asset(
                    'assets/logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.fill,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: Text('Flutter Center'))
              ],
            ),
          );
        }
      ),
      for (final item in TabList)
        Builder(
          builder: (context) {
            final theme = ShadTheme.of(context);
            final currentPath = GoRouterState.of(context).uri.path;
            final isActive = item.link == currentPath;
            return ShadButton.ghost(
              backgroundColor: isActive ? theme.colorScheme.selection : null,
              onPressed: () {
                context.go(item.link);
              },
              leading: Icon(item.icon),
              child: Text(item.name),
            );
          },
        ),
    ],
  );
}
