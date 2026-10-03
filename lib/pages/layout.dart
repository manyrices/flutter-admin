import 'package:admin/widget/navigation.dart';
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
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/bg.png"),
          fit: BoxFit.cover,
        ),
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
    );
  }
}

class LargeLayout extends StatelessWidget {
  const LargeLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadResizablePanelGroup(
        dividerColor: const Color.fromARGB(00, 00, 00, 00),
        children: [
          ShadResizablePanel(
            id: 0,
            defaultSize: .1,
            minSize: .1,
            child: LeftNav(),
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
    return ShadResizablePanelGroup(
        axis: Axis.vertical,
        children: [
          ShadResizablePanel(
            id: 0,
            defaultSize: 0.9,
            minSize: 0.1,
            child: child,
          ),
          ShadResizablePanel(
            id: 1,
            defaultSize: 0.1,
            minSize: 0.1,
            child: Center(child: PhoneTabBar()),
          ),
        ],
      );
  }
}
