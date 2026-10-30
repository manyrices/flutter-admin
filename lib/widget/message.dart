import 'package:admin/config/fetch.dart';
import 'package:admin/config/routes.dart';
import 'package:admin/widget/tip.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 全局消息提示。用法：Message.error('网络超时')
///
/// context 取自 go_router 的全局 navigatorKey，不依赖调用方所在的 widget 树，
/// 因此在网络层、provider 等非 UI 代码里也可以直接使用
class Message {
  Message._();

  static BuildContext? get _context =>
      appRouter.routerDelegate.navigatorKey.currentContext;

  /// 注意这里不能用 [_context]：Navigator 的 context 在 Overlay 之上，
  /// Overlay.maybeOf 找不到它自己的 Overlay，必须直接拿 OverlayState。
  static OverlayState? get _overlay =>
      appRouter.routerDelegate.navigatorKey.currentState?.overlay;

  /// 居中轻提示，不依赖调用方所在的 widget 树
  static void tip(String text) {
    final overlay = _overlay;
    if (overlay == null) {
      debugPrint('Tip 未展示（Overlay 不可用）');
      return;
    }
    showTipOnOverlay(overlay, text);
  }

  static void success(String text) => _show(
    ShadToast.raw(
      variant: ShadToastVariant.primary,
      title: const Text('成功'),
      description: Text(text),
    ),
  );

  static void error(String text) => _show(
    ShadToast.destructive(title: const Text('错误'), description: Text(text)),
  );

  static void info(String text) => _show(
    ShadToast.raw(variant: ShadToastVariant.primary, description: Text(text)),
  );

  /// 统一展示异常信息：ApiException 取其 message，其余按未知错误处理
  static void exception(Object e) {
    if (e is ApiException) {
      error(e.message);
    } else {
      error('未知错误：$e');
    }
  }

  static void _show(ShadToast toast) {
    final ctx = _context;
    if (ctx == null) {
      // 路由尚未就绪（如 app 启动早期请求失败），至少输出到日志
      debugPrint('Message 未展示（context 不可用）');
      return;
    }
    ShadToaster.of(ctx).show(toast);
  }
}
