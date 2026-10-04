import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

Widget phoneTabBar() {
  return Row(
    crossAxisAlignment: .stretch,
    children: [
      for (final item in tabList)
        Expanded(
          child: Builder(
            builder: (context) {
              final theme = ShadTheme.of(context);
              final currentPath = GoRouterState.of(context).uri.path;
              final isActive = item.link == currentPath;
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
            },
          ),
        ),
    ],
  );
}

class HeaderNav extends StatefulWidget {
  const HeaderNav({super.key});

  @override
  State<HeaderNav> createState() => _HeaderNav();
}

class _HeaderNav extends State<HeaderNav> {
  bool isBig = false;
  int selectIndex = 2;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: _NavButton()
    );
  }
}

class _NavButton extends ConsumerWidget {
  // const _NavButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(TabLinkProvider);
    final theme = ShadTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in headNavList)
          GestureDetector(
            onTap: () {
                ref.read(TabLinkProvider.notifier).changeTabLink(item.link);
            },
            child: Container(
              color: const Color(0x00000000), //设置背景颜色，不然导致点击穿透，没有效果
              height: double.infinity,
              width: 80,
              alignment: Alignment.center,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 100),
                style: TextStyle(
                  fontSize: currentTab == item.link ? 22 : 18,
                  color: currentTab == item.link
                      ? theme.colorScheme.foreground
                      : theme.colorScheme.mutedForeground,
                ),
                child: Text(item.name, textAlign: TextAlign.center),
              ),
            ),
          )
      ],
    );
  }
}

Widget leftNav() {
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
      for (final item in tabList)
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
