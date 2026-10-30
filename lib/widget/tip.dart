import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const _tipVisibleDuration = Duration(seconds: 2);
const _tipFadeDuration = Duration(milliseconds: 300);

/// 当前显示的提示，保证同一时间最多一条。
OverlayEntry? _currentTip;

/// 显示一条 2 秒后自动消失的居中轻提示。
///
/// - 挂在 rootOverlay 上，不会被路由或局部 Overlay 挡住；
/// - 连续调用只保留最后一条，不会叠加；
/// - 移除后必定 dispose，不泄漏 OverlayEntry；
/// - context 已失效时静默返回，不抛异常。
void showTip(BuildContext context, String message) {
  if (!context.mounted) return;

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  // 在调用方 context 上解析主题（listen: false，避免在 build 之外建立依赖），
  // 而不是在 OverlayEntry 的 builder 里取——那里拿不到页面级的 ShadTheme 覆盖。
  showTipOnOverlay(
    overlay,
    message,
    colors: ShadTheme.maybeOf(context, listen: false)?.colorScheme,
  );
}

/// 不依赖 BuildContext 的版本：单例、网络层等拿不到 UI context 的地方用它。
///
/// [overlay] 通常取 `navigatorKey.currentState?.overlay`。
void showTipOnOverlay(
  OverlayState overlay,
  String message, {
  ShadColorScheme? colors,
}) {
  if (!overlay.mounted) return;

  _dismissTip();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _TipView(
      message: message,
      colors: colors,
      onDismissed: () => _dismissTip(entry),
    ),
  );
  _currentTip = entry;
  overlay.insert(entry);
}

/// 带 [entry] 调用时只移除这一条：防止旧提示的延时回调把刚替换上的新提示一起关掉。
void _dismissTip([OverlayEntry? entry]) {
  final current = _currentTip;
  if (current == null || (entry != null && !identical(current, entry))) return;
  _currentTip = null;
  current.remove();
  current.dispose();
}

class _TipView extends StatefulWidget {
  const _TipView({
    required this.message,
    required this.colors,
    required this.onDismissed,
  });

  final String message;
  final ShadColorScheme? colors;
  final VoidCallback onDismissed;

  @override
  State<_TipView> createState() => _TipViewState();
}

class _TipViewState extends State<_TipView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _tipFadeDuration,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // 淡出结束后再通知移除，避免用第二个写死 300ms 的 Future 去猜动画时长
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) widget.onDismissed();
    });
    _controller.forward();
    _timer = Timer(_tipVisibleDuration, _hide);
  }

  void _hide() {
    if (mounted) _controller.reverse();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors ?? ShadTheme.of(context).colorScheme;

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _opacity,
              child: Semantics(
                container: true,
                liveRegion: true,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.message,
                      style: TextStyle(color: colors.primary, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
