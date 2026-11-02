import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:better_player_platform_interface/better_player_platform_interface.dart';
import 'package:better_player_web/better_player_web.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Web 端 better_player 的补丁层。
///
/// 一、丢弃直播源的 seek 请求。
///
/// better_player_web 会在 `<video>` 的 `seeked` 事件里上报
/// `VideoEventType.seek`（当前位置是 `videoElement.currentTime`），
/// better_player 收到后又会把当前 position 再 seek 回去一次。
/// 直播流上浏览器会自己调整 live edge，这个回声会把 currentTime
/// 重新写一次（常常是 0），画面就表现为一帧一帧往回闪。
/// 直播不需要 seek（控件对直播也隐藏了进度条），这里把直播 texture
/// 的 seek 请求丢掉，其余调用原样透传。
///
/// 二、修复退出全屏后画面黑屏（声音还在）。
///
/// better_player 的全屏是 push 一个路由，路由里用同一个 controller 再渲染一份
/// `PlayerWithControls`。Web 端两份视图的 viewType 相同，而 better_player_web
/// 注册的 view factory 返回的是**同一个** `<video>` 元素：第二次挂载会把这个
/// 元素从原视图的 `<flt-platform-view>` 里搬进全屏路由的容器（一个 DOM 节点
/// 只能有一个父节点）。退出全屏时全屏路由销毁，它自己的 `<flt-platform-view>`
/// 连同里面的 `<video>` 一起被移除，原视图又不会重新调用一次 factory，
/// 所以原位置只剩黑底；元素本身还在播放，于是“黑屏但有声音”。
///
/// 修复见 [ResilientVideoView]：发现 `<video>` 脱离 DOM 就重建一次
/// `HtmlElementView`，引擎会重新调用 factory，把同一个元素挂回来。
class LiveSeekGuardWeb extends BetterPlayerWeb {
  LiveSeekGuardWeb._();

  static final LiveSeekGuardWeb instance = LiveSeekGuardWeb._();

  static final Set<String> _liveUrls = <String>{};

  static void registerLiveUrl(String url) => _liveUrls.add(url);

  final Map<int, String?> _uriByTexture = <int, String?>{};

  @override
  Future<void> setDataSource(int? textureId, DataSource dataSource) async {
    if (textureId != null) {
      _uriByTexture[textureId] = dataSource.uri;
    }
    await super.setDataSource(textureId, dataSource);
  }

  @override
  Future<void> seekTo(int? textureId, Duration? position) async {
    final uri = textureId == null ? null : _uriByTexture[textureId];
    if (uri != null && _liveUrls.contains(uri)) {
      return;
    }
    await super.seekTo(textureId, position);
  }

  @override
  Future<void> dispose(int? textureId) async {
    if (textureId != null) {
      _uriByTexture.remove(textureId);
    }
    await super.dispose(textureId);
  }

  @override
  Widget buildView(int? textureId) {
    if (textureId == null) {
      return const SizedBox.shrink();
    }
    // better_player_web 的 create() 里 viewId 固定是 'better_player_web_$id'，
    // 而返回的 textureId 就是那个 id，所以这里可以原样还原 viewType。
    return ResilientVideoView(
      viewType: 'better_player_web_$textureId',
    );
  }
}

/// 能自我修复的 `HtmlElementView`。
///
/// 正常情况它就是一层壳；当 view factory 返回的 `<video>` 元素被移出 DOM
/// （退出全屏时会发生）时，递增 key 重建 `HtmlElementView`，让引擎重新调用
/// factory 把同一个元素挂回当前容器。重建不会重新加载视频，播放和声音都不中断。
class ResilientVideoView extends StatefulWidget {
  const ResilientVideoView({required this.viewType, super.key});

  final String viewType;

  @override
  State<ResilientVideoView> createState() => _ResilientVideoViewState();
}

class _ResilientVideoViewState extends State<ResilientVideoView> {
  /// 变化时强制重建 HtmlElementView。
  int _generation = 0;

  /// view factory 返回的 `<video>` 元素（每次 factory 被调用都会是同一个）。
  web.Node? _videoNode;

  /// 连续检测到脱离文档的次数，用来过滤平台视图切换瞬间的短暂脱离。
  int _disconnectedChecks = 0;

  Timer? _watchdog;

  @override
  void initState() {
    super.initState();
    // 全屏路由销毁是异步的（退场动画结束后才移除 DOM），没有可靠的回调可挂，
    // 这里低频轮询元素是否还在文档上。检查本身只是一个布尔读取，开销可以忽略。
    _watchdog = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted) return;
      final node = _videoNode;
      if (node == null) return;
      if (node.isConnected) {
        _disconnectedChecks = 0;
        return;
      }
      // 平台视图切换时元素会短暂脱离文档（进入全屏的第一帧就是这种情况）。
      // 只在连续两次检查都脱离时才重建，否则会把元素从全屏视图里抢回来，
      // 全屏反而黑掉。
      _disconnectedChecks++;
      if (_disconnectedChecks >= 2) {
        _disconnectedChecks = 0;
        setState(() => _generation++);
      }
    });
  }

  @override
  void didUpdateWidget(ResilientVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewType != widget.viewType) {
      _videoNode = null;
      _generation++;
    }
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(
      key: ValueKey(_generation),
      viewType: widget.viewType,
      onPlatformViewCreated: (id) {
        final element = ui_web.platformViewRegistry.getViewById(id) as JSAny?;
        if (element.isA<web.Node>()) {
          _videoNode = element as web.Node;
        }
      },
    );
  }
}

/// 安装补丁层（插件注册早于 main，这里覆盖它）。
void installLiveSeekGuard() {
  BetterPlayerPlatform.instance = LiveSeekGuardWeb.instance;
}

/// 登记一个直播地址，后续它的 seek 会被忽略。
void registerLiveUrl(String url) => LiveSeekGuardWeb.registerLiveUrl(url);
