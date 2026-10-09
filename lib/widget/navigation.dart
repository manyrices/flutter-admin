import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/popover.dart';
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

class HeaderNav extends ConsumerWidget {
  const HeaderNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const HeaderButton();
  }
}

class HeaderButton extends ConsumerWidget {
  const HeaderButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(carouselControllerProvider);
    final pageIndex = ref.watch(pageIndexProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in headNavList.asMap().entries)
            GestureDetector(
              onTap: () {
                controller.jumpToPage(item.key);
                ref.read(pageIndexProvider.notifier).setIndex(item.key);
              },
              child: Container(
                color: const Color(0x00000000), //设置背景颜色，不然导致点击穿透，没有效果
                height: double.infinity,
                width: 80,
                alignment: Alignment.center,
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 100),
                  style: TextStyle(
                    fontSize: pageIndex == item.key ? 22 : 18,
                    color: pageIndex == item.key
                        ? ShadTheme.of(context).colorScheme.foreground
                        : ShadTheme.of(context).colorScheme.mutedForeground,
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

Widget leftNav() {
  return LayoutBuilder(
    builder: (context, constraints) {
      return Column(
        crossAxisAlignment: .stretch,
        mainAxisAlignment: .spaceBetween,
        children: [
          Column(
            crossAxisAlignment: .stretch,
            children: [
              Container(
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
                    Flexible(
                      child: Text(
                        constraints.maxWidth > 110 ? 'Flutter Center' : '',
                      ),
                    ),
                  ],
                ),
              ),
              LeftBtn(constraints: constraints),
            ],
          ),
          BoltPopover(),
        ],
      );
    },
  );
}

class LeftBtn extends StatelessWidget {
  const LeftBtn({super.key, required this.constraints});
  final BoxConstraints constraints;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        for (final item in tabList)
          Builder(
            builder: (ctx) {
              final theme = ShadTheme.of(context);
              final currentPath = GoRouterState.of(context).uri.path;
              final isActive = item.link == currentPath;
              return ShadButton.ghost(
                backgroundColor: isActive ? theme.colorScheme.selection : null,
                onPressed: () {
                  context.go(item.link);
                },
                leading: Icon(item.icon),
                child: constraints.maxWidth > 110 ? Text(item.name) : null,
              );
            },
          ),
      ],
    );
  }
}

const bottomList = [
  LucideIcons.bolt,
  LucideIcons.layoutDashboard,
  LucideIcons.circleQuestionMark,
];

Widget bottomNav(BoxConstraints constraints) {
  return Builder(
    builder: (context) {
      return Row(
        mainAxisAlignment: .center,
        children: [
          for (final item in bottomList)
            if (constraints.maxWidth < 130)
              Expanded(
                child: ShadIconButton.ghost(
                  icon: Icon(item, size: 18),
                  onPressed: () {
                    
                  },
                ),
              )
            else
              ShadIconButton.ghost(icon: Icon(item, size: 18), onPressed: () {}),
        ],
      );
    }
  );
}

