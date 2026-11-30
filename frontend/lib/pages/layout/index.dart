import 'dart:ui' as ui;

import 'package:admin/pages/layout/large_layout.dart';
import 'package:admin/pages/layout/phone_tab_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
    final path = GoRouterState.of(context).uri.path;
    // 这里传进来的 child 是 go_router 的 shell Navigator（带一个全局 Key）。
    // 不能用 AnimatedSwitcher/KeyedSubtree 做转场：路径变化时新旧 Navigator 会
    // 同时留在树里，触发 "Duplicate GlobalKey detected in widget tree"。
    // 因此只对同一个子树做淡入 + 轻微上浮。
    // final animatedChild = _PageTransition(path: path, child: widget.child);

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

class _PageTransition extends StatefulWidget {
  const _PageTransition({required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  State<_PageTransition> createState() => _PageTransitionState();
}

class _PageTransitionState extends State<_PageTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didUpdateWidget(covariant _PageTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.012),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}


class PhoneLayout extends StatelessWidget {
  const PhoneLayout({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(child: child),
        // 毛玻璃底栏：模糊下面的极光背景，切换主题时光晕颜色会从底栏透出来
        ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: colorTheme.background.withValues(alpha: 0.66),
                border: Border(
                  top: BorderSide(
                    color: colorTheme.border.withValues(alpha: 0.7),
                  ),
                ),
              ),
              child: phoneTabBar(),
            ),
          ),
        ),
      ],
    );
  }
}
