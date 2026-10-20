import 'package:admin/pages/layout/left_nav.dart';
import 'package:admin/pages/layout/phone_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AdaptiveLayout extends StatefulWidget {
  const AdaptiveLayout({super.key, required this.child});
  final Widget child;

  @override
  State<AdaptiveLayout> createState() => _AdaptiveLayoutState();
}

class _AdaptiveLayoutState extends State<AdaptiveLayout> {
  @override
  Widget build(BuildContext context) {
    // ShadApp 不会自动提供 Material 祖先，ListTile/InkWell 等 Material 组件需要它；
    // 用 transparency 类型只提供墨水效果，不盖底色
    return Material(
      type: MaterialType.transparency,
      child: Container(
        decoration: const BoxDecoration(
          // image: DecorationImage(
          //   image: AssetImage("assets/bg.png"),
          //   fit: BoxFit.cover,
          // ),
        ),
        child: ShadResponsiveBuilder(
          builder: (context, breakpoint) {
            if (breakpoint >= ShadTheme.of(context).breakpoints.sm) {
              return LargeLayout(child: widget.child);
            } else {
              return PhoneLayout(child: widget.child);
            }
          },
        ),
      ),
    );
  }
}

class LargeLayout extends StatelessWidget {
  const LargeLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return ShadResizablePanelGroup(
        dividerColor: const Color.fromARGB(00, 00, 00, 00),
        children: [
          ShadResizablePanel(
            id: 0,
            defaultSize: .07,
            minSize: .07,
            child: leftNav(),
          ),
          ShadResizablePanel(
            id: 1,
            defaultSize: .5,
            child: child
          ),
        ],
      );
  }
}

class PhoneLayout extends StatelessWidget {
  const PhoneLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
  return Column(
    children: [
      // child,
      Expanded(child: child),
      SizedBox(
        height: 60,
        child: phoneTabBar(),
      )
      
    ],
  );
}
}
