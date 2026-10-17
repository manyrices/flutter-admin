import 'package:flutter/material.dart';

/// 让 carousel / list 的 item 滚出视口后不被销毁。
///
/// carousel_slider 内部就是 `PageView.builder`，它用的 `SliverChildBuilderDelegate`
/// 默认 `addAutomaticKeepAlives: true`，所以只要 item 主动请求 keep-alive 就能留住。
/// 但 carousel_slider 没有暴露 `allowImplicitScrolling`，PageView 的 cacheExtent 恒为 0，
/// 不包这一层的话滚出视口的 item 会被直接 dispose——状态丢失、视频重头播、请求重发。
///
/// 用法：
/// ```dart
/// items: pages.map((page) => KeepAliveItem(child: page)).toList(),
/// ```
///
/// [alive] 做成可变的，是为了控制代价：默认全保活，但像视频流这种重 item
/// 可以只保活附近几页，翻页时改 [alive] 即可，不必把所有 item 都留在内存里。
class KeepAliveItem extends StatefulWidget {
  const KeepAliveItem({super.key, required this.child, this.alive = true});

  final Widget child;

  /// 是否保活。变化时会重新向最近的 [AutomaticKeepAlive] 注册/注销。
  final bool alive;

  @override
  State<KeepAliveItem> createState() => _KeepAliveItemState();
}

class _KeepAliveItemState extends State<KeepAliveItem>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => widget.alive;

  @override
  void didUpdateWidget(KeepAliveItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.alive != oldWidget.alive) {
      updateKeepAlive();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // 混入要求必须调用，首次 build 靠它发起 KeepAliveNotification
    return widget.child;
  }
}
