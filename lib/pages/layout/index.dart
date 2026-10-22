import 'package:admin/pages/layout/large_layout.dart';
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
    return Material(
      type: MaterialType.transparency,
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


class PhoneLayout extends StatelessWidget {
  const PhoneLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // child,
        Expanded(child: child),
        SizedBox(height: 60, child: phoneTabBar()),
      ],
    );
  }
}
