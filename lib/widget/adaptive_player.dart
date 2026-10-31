import 'package:admin/widget/live_seek_guard.dart';
import 'package:flutter/material.dart';
import 'package:better_player/better_player.dart';

/// 自适应播放器：外框始终填满父容器，视频内容在内部等比缩放（BoxFit），
/// 窗口缩放时外框跟随容器变化，不产生留白，视频本身不变形。
class AdaptivePlayer extends StatefulWidget {
  const AdaptivePlayer({
    super.key,
    required this.url,
    this.playing = true,
    this.fit = BoxFit.contain,
    // 父容器高度无约束（如放在 Column 里）时使用的兜底外框比例
    this.fallbackAspectRatio = 16 / 9,
    this.live = false,
  });

  final String url;
  final bool live;

  /// 是否播放。视频流里只有当前页传 true，翻页时由父级切换，
  /// 否则相邻两页会同时出声。
  final bool playing;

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
    // 直播源交给补丁层处理：better_player 会把播放器的内部 seek 再 seek
    // 回去一次，直播上会表现为画面一帧一帧往回闪，详见 live_seek_guard.dart。
    if (widget.live) {
      registerLiveUrl(widget.url);
    }
    _controller = BetterPlayerController(
      PlayerConfiguration(
        aspectRatio: widget.fallbackAspectRatio,
        fit: widget.fit,
        // 自动播放交给 autoPlay 而不是在 initState 里调 play()：
        // 这时数据源还没初始化，直接调 play() 会抛 StateError。
        // autoPlay 是 better_player 在初始化完成后自己触发的。
        autoPlay: widget.playing,
      ),
      betterPlayerDataSource: PlayerDataSource.network(
        widget.url,
        liveStream: widget.live,
      ),
    )..addEventsListener(_onPlayerEvent);
  }

  void _onPlayerEvent(PlayerEvent event) {
    // 初始化完成前 playing 可能已经变过（比如快速翻页），
    // 用最新值补一次，否则这一页会一直停在首帧不播
    if (event.betterPlayerEventType == PlayerEventType.initialized) {
      _syncPlayback();
    }
  }

  @override
  void didUpdateWidget(AdaptivePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing != oldWidget.playing) {
      _syncPlayback();
    }
  }

  void _syncPlayback() {
    // play()/pause() 在引擎未就绪时会抛 StateError，等 initialized 事件再补
    if (!_controller.isInitialized) return;
    if (widget.live) _controller.setVolume(0);
    if (widget.playing) {
      _controller.play();
    } else {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    _controller.removeEventsListener(_onPlayerEvent);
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
