import 'package:admin/config/store.dart';
import 'package:admin/pages/layout/left_nav.dart';
import 'package:admin/pages/message/index.dart';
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
        return Row(
          children: [
            SizedBox(width: totalWidth * 0.15, child: leftNav()),
            Expanded(child: widget.child),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              width: expanded ? totalWidth * 0.2 : 0,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              child: const Center(child: MessagePage()),
            ),
          ],
        );
      },
    );
  }
}
