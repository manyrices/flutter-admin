import 'package:flutter/material.dart';
import 'package:better_player/better_player.dart';

/// 自适应播放器：外框始终填满父容器，视频内容在内部等比缩放（BoxFit），
/// 窗口缩放时外框跟随容器变化，不产生留白，视频本身不变形。
class AdaptivePlayer extends StatefulWidget {
  const AdaptivePlayer({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    // 父容器高度无约束（如放在 Column 里）时使用的兜底外框比例
    this.fallbackAspectRatio = 16 / 9,
  });

  final String url;
  final BoxFit fit;
  final double fallbackAspectRatio;

  @override
  State<AdaptivePlayer> createState() => _AdaptivePlayerState();
}

class _AdaptivePlayerState extends State<AdaptivePlayer> {
  late final BetterPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BetterPlayerController(
      PlayerConfiguration(
        aspectRatio: widget.fallbackAspectRatio,
        fit: widget.fit,
      ),
      betterPlayerDataSource: PlayerDataSource.network(widget.url),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 让播放器外框比例始终等于父容器的实际比例，
        // 窗口缩放时外框填满容器，视频在内部按 fit 自适应。
        // 注意：必须在 build 期间同步设置——setOverriddenAspectRatio 不会触发
        // 播放器子树重建，若放到 post-frame 回调里，新比例要等下一次重建
        // （如点击播放）才生效。同步设置后，本帧构建 BetterPlayer 子树时即生效。
        final ratio = constraints.maxWidth / constraints.maxHeight;
        if (ratio.isFinite && ratio > 0) {
          _controller.setOverriddenAspectRatio(ratio);
        }
        return BetterPlayer(controller: _controller);
      },
    );
  }
}
