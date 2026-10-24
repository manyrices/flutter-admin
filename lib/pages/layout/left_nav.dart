import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/popover.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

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
          bottomNav(constraints),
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
                  final isLarger = MediaQuery.sizeOf(context).width >= ShadTheme.of(context).breakpoints.lg.value;
                  if (item.link == '/message' && isLarger) {
                    layoutExpanded.value = !layoutExpanded.value;
                  } else {
                    context.go(item.link);
                  }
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
  BoltPopover(),
  DashboardPopover(),
  QuestionPopover(),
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
                child: item
              )
            else
              item
        ],
      );
    }
  );
}

