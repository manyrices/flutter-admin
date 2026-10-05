import 'package:admin/config/config.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';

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

class HeaderNav extends StatelessWidget {
  const HeaderNav({super.key, required this.controller, required this.pageIndex});

  final CarouselSliderController controller;
  final ValueNotifier<int> pageIndex;
  @override
  Widget build(BuildContext context) {
    return HeaderButton(controller: controller, pageIndex: pageIndex);
  }
}

class HeaderButton extends StatefulWidget {
  const HeaderButton({
    super.key,
    required this.controller,
    required this.pageIndex,
  });

  final ValueNotifier<int> pageIndex;
  final CarouselSliderController controller;
  @override
  State<HeaderButton> createState() => _HeaderButton();
}

class _HeaderButton extends State<HeaderButton> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in headNavList.asMap().entries)
            GestureDetector(
              onTap: () {
                widget.controller.jumpToPage(item.key);
                widget.pageIndex.value = item.key;
              },
              child: ValueListenableBuilder<int>(
                valueListenable: widget.pageIndex,
                builder: (context, value, child) {
                  return Container(
                    color: const Color(0x00000000), //设置背景颜色，不然导致点击穿透，没有效果
                    height: double.infinity,
                    width: 80,
                    alignment: Alignment.center,
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 100),
                      style: TextStyle(
                        fontSize: value == item.key ? 22 : 18,
                        color: value == item.key
                            ? ShadTheme.of(context).colorScheme.foreground
                            : ShadTheme.of(context).colorScheme.mutedForeground,
                      ),
                      child: Text(item.value.name, textAlign: TextAlign.center),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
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
                Flexible(child: Text('Flutter Center')),
              ],
            ),
          );
        },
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
