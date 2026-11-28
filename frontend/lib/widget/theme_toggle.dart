import 'package:admin/config/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 明暗主题切换按钮。
///
/// 图标做旋转 + 缩放 + 淡入淡出的切换动画，主题颜色由 ShadAnimatedTheme 过渡。
class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key, this.compact = false});

  /// 紧凑模式：放在菜单项右侧或手机底部导航时使用
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shad = ShadTheme.of(context);
    final size = compact ? 30.0 : 36.0;

    return Tooltip(
      message: isDark ? '切换到浅色模式' : '切换到深色模式',
      waitDuration: const Duration(milliseconds: 400),
      child: ShadIconButton.ghost(
        width: size,
        height: size,
        padding: EdgeInsets.zero,
        backgroundColor: shad.colorScheme.secondary,
        hoverBackgroundColor: shad.colorScheme.selection,
        foregroundColor: shad.colorScheme.primary,
        hoverForegroundColor: shad.colorScheme.primary,
        onPressed: () => ref
            .read(themeModeProvider.notifier)
            .setMode(isDark ? ThemeMode.light : ThemeMode.dark),
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return RotationTransition(
              turns: Tween<double>(begin: 0.6, end: 1).animate(animation),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
            );
          },
          child: Icon(
            isDark ? LucideIcons.sun : LucideIcons.moon,
            key: ValueKey(isDark),
            size: compact ? 16 : 18,
          ),
        ),
      ),
    );
  }
}
