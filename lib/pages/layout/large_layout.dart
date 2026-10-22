import 'package:admin/config/store.dart';
import 'package:admin/pages/layout/left_nav.dart';
import 'package:flutter/material.dart';

class LargeLayout extends StatefulWidget {
  const LargeLayout({super.key, required this.child});
  final Widget child;

  @override
  State<LargeLayout> createState() => _LargeLayoutState();
}

class _LargeLayoutState extends State<LargeLayout> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: layoutExpanded,
      builder: (context, expanded, _) {
        final totalWidth = MediaQuery.sizeOf(context).width;
        return AnimatedContainer(
          duration: Duration(microseconds: 400),
          curve: Curves.easeInOutCubic,
          child: Row(
            children: [
              SizedBox(width: totalWidth * 0.15, child: leftNav()),
              Expanded(child: widget.child),
              SizedBox(
                width: expanded ? MediaQuery.sizeOf(context).width * 0.2 : 0,
                child: const Center(child: Text('hello')),
              ),
            ],
          ),
        );
      },
    );
  }
}
