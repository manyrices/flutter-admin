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
    final totalWidth = MediaQuery.sizeOf(context).width;
    final panelWidth = totalWidth * 0.2;
    return ValueListenableBuilder<bool>(
      valueListenable: layoutExpanded,
      builder: (context, expanded, _) {
        return Row(
          children: [
            SizedBox(width: totalWidth * 0.15, child: leftNav()),
            Expanded(child: widget.child),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              width: expanded ? panelWidth : 0,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(),
              // 内部始终按最终宽度布局，动画只改变裁剪范围。
              // 否则 MessagePage 会被逐帧压窄：ShadInput / ListTile 会 overflow，
              // 列表、图片也要逐帧重新布局，导致动画卡顿。
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: panelWidth,
                maxWidth: panelWidth,
                child: RepaintBoundary(
                  child: Container(
                    padding: EdgeInsets.all(10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                      child: MessagePage(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
