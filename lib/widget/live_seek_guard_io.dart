import 'dart:io' show Platform;

import 'package:better_player_platform_interface/better_player_platform_interface.dart';
import 'package:better_player_windows/better_player_windows.dart';

/// Windows 端 better_player 的补丁层：丢弃直播源的 seek 请求。
///
/// 为什么需要它：
/// 1. better_player_windows 会把 libmpv 的**内部**重定位（直播 HLS 的滑动
///    窗口里旧段过期后，libavformat 自己做的 seek）也当成普通 seek 事件
///    上报给 Dart（mpv_player.dart 的 MpvEventId.seek 分支）；
/// 2. better_player 收到 seek 事件后，会把当时的 position 再 seek 回去一次
///    （player_engine_controller.dart 的 VideoEventType.seek 分支）；
/// 3. 直播流上这个 position 经常取到 0，于是每次窗口刷新都会发一条
///    `seek 0 absolute+exact`，解码器被清空、从窗口开头重新出帧——
///    画面表现就是一帧一帧往回闪。
///
/// 直播本身不需要 seek（Web 控件对 isLiveStream 也隐藏了进度条），所以
/// 这里直接把直播 texture 的 seek 请求丢掉，其余调用原样透传。
class LiveSeekGuard extends BetterPlayerWindows {
  LiveSeekGuard._();

  static final LiveSeekGuard instance = LiveSeekGuard._();

  /// 由 AdaptivePlayer 在创建控制器前登记（live: true 的地址）
  static final Set<String> _liveUrls = <String>{};

  static void registerLiveUrl(String url) => _liveUrls.add(url);

  /// textureId -> 数据源 uri，用来判断某次 seek 是不是针对直播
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
}

/// 安装补丁层。必须在插件注册之后调用（`main` 里即可，插件注册早于 main）。
void installLiveSeekGuard() {
  if (!Platform.isWindows) return;
  BetterPlayerPlatform.instance = LiveSeekGuard.instance;
}

/// 登记一个直播地址，后续它的 seek 会被忽略。非 Windows 平台为空操作。
void registerLiveUrl(String url) {
  if (!Platform.isWindows) return;
  LiveSeekGuard.registerLiveUrl(url);
}
