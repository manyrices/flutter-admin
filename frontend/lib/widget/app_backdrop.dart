import 'package:admin/config/theme.dart';
import 'package:flutter/material.dart';

/// 静态主题背景。
///
/// 只绘制随主题插值的基础渐变，不做任何流动光晕或动画；
/// 切明暗、换主题色时颜色仍由 AnimatedTheme 连续过渡。
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final surface = AppSurfaceTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
          colors: [surface.surfaceTop, surface.surfaceBottom],
        ),
      ),
      child: child,
    );
  }
}
