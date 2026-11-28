import 'dart:async';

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

  /// 因不可见而暂停之前是否在播放，恢复可见时据此决定是否继续播。
  bool _wasPlayingBeforeHidden = false;

  /// 是否刚经历过全屏。用来识别全屏路由退场时产生的尾随可见性回调。
  bool _wasInFullscreen = false;

  /// 全屏切换期间忽略可见性回调。
  ///
  /// better_player 默认会根据可见性自动暂停/恢复：全屏路由盖住原视图时
  /// 原视图会收到“不可见”并暂停，退出全屏时又会被“可见”恢复，而且它记录的
  /// “暂停前是否在播”会跨全屏残留 —— 结果就是进出全屏会改掉播放/暂停状态，
  /// 在某个页面手动暂停过的视频退出全屏后还会自己播起来。
  /// 这里接管可见性逻辑，全屏切换期间一律不动播放状态。
  bool _ignoreVisibility = false;

  /// 退出全屏后等退场动画和可见性回调都走完（VisibilityDetector 默认还有
  /// 500ms 的合并窗口，加上 300ms 退场动画，留足余量）。
  Timer? _fullscreenExitGrace;

  /// 全屏切换前的播放状态，切换落定后据此恢复。
  bool _playbackBeforeFullscreen = false;
  Timer? _fullscreenPlaybackRestore;

  /// 全屏状态变化走 controller 事件：无论是点播放器里的退出按钮，还是浏览器
  /// 后退把全屏路由 pop 掉，exitFullScreen() 都会发出 hideFullscreen。
  /// （播放器的 openFullscreen/hideFullscreen 事件只在按钮路径发出，不够。）
  StreamSubscription? _controllerEventSubscription;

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
        // 接管可见性自动播放/暂停，交给 _onVisibilityChanged 处理。
        playerVisibilityChangedBehavior: _onVisibilityChanged,
      ),
      betterPlayerDataSource: PlayerDataSource.network(
        widget.url,
        liveStream: widget.live,
      ),
    )..addEventsListener(_onPlayerEvent);

    _controllerEventSubscription = _controller.controllerEventStream.listen((
      event,
    ) {
      // PlayerControllerEvent 没有从包入口导出，用枚举的 name 判断。
      switch (event.name) {
        case 'openFullscreen':
          _wasInFullscreen = true;
          _onFullscreenTransition(entering: true);
        case 'hideFullscreen':
          _beginFullscreenExitGrace();
          _onFullscreenTransition(entering: false);
      }
    });
  }

  void _onPlayerEvent(PlayerEvent event) {
    // 初始化完成前 playing 可能已经变过（比如快速翻页），
    // 用最新值补一次，否则这一页会一直停在首帧不播
    if (event.betterPlayerEventType == PlayerEventType.initialized) {
      _wasPlayingBeforeHidden = false;
      _syncPlayback();
    }
  }

  /// 记录全屏切换前的播放状态，切换落定后恢复。
  ///
  /// Web 端 Flutter 每次重建 HtmlElementView，view factory 都会把同一个
  /// <video> 元素先 append 进一个还没插入文档的新容器：元素短暂脱离 DOM，
  /// Chrome 会自动把它 pause（换父节点不会，脱离文档会，已用 headless
  /// Chrome 验证）。better_player 默认的可见性自动播放会顺手把它 play 回来，
  /// 但可见性逻辑现在由我们接管，所以必须在这里显式恢复。
  void _onFullscreenTransition({required bool entering}) {
    // isPlaying() 在引擎还没建好时会抛 StateError（全屏按钮此时也不可用）。
    if (!_controller.isEngineReady) return;
    _playbackBeforeFullscreen = _controller.isPlaying() ?? false;
    _fullscreenPlaybackRestore?.cancel();
    _fullscreenPlaybackRestore = Timer(
      // 进入全屏时平台视图切换发生在路由刚 push 的头几帧；退出全屏还要等
      // 退场动画结束、全屏视图销毁（约 300ms），再留一点余量。
      Duration(milliseconds: entering ? 600 : 1000),
      () {
        if (!mounted || !_controller.isInitialized) return;
        final playing = _controller.isPlaying() ?? false;
        if (_playbackBeforeFullscreen == playing) return;
        if (_playbackBeforeFullscreen) {
          unawaited(_controller.play().catchError((_) {}));
        } else {
          unawaited(_controller.pause().catchError((_) {}));
        }
      },
    );
  }

  void _beginFullscreenExitGrace() {
    _ignoreVisibility = true;
    _fullscreenExitGrace?.cancel();
    _fullscreenExitGrace = Timer(const Duration(milliseconds: 1200), () {
      _ignoreVisibility = false;
      _wasInFullscreen = false;
    });
  }

  /// 替代 better_player 默认的可见性自动播放/暂停。
  void _onVisibilityChanged(double visibilityFraction) {
    final isFullscreen = _controller.isFullScreen;
    if (isFullscreen) {
      // 进入全屏时原视图被路由盖住，它收到的“不可见”不代表用户暂停了。
      _wasInFullscreen = true;
      return;
    }
    if (_wasInFullscreen) {
      // 通过浏览器后退等没有 hideFullscreen 事件的方式退出全屏时，
      // 靠“刚才是全屏、现在不是”来识别退场，并忽略这期间的回调。
      _beginFullscreenExitGrace();
      return;
    }
    if (_ignoreVisibility || !_controller.isInitialized) return;

    if (visibilityFraction == 0) {
      final playing = _controller.isPlaying() ?? false;
      _wasPlayingBeforeHidden = playing;
      if (playing) {
        _controller.pause();
      }
    } else if (_wasPlayingBeforeHidden) {
      _wasPlayingBeforeHidden = false;
      if (!(_controller.isPlaying() ?? false)) {
        _controller.play();
      }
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
    _fullscreenExitGrace?.cancel();
    _fullscreenPlaybackRestore?.cancel();
    _controllerEventSubscription?.cancel();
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
