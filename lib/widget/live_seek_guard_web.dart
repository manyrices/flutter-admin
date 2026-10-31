import 'package:better_player_platform_interface/better_player_platform_interface.dart';
import 'package:better_player_web/better_player_web.dart';

/// Web 端 better_player 的补丁层：丢弃直播源的 seek 请求。
///
/// better_player_web 会在 `<video>` 的 `seeked` 事件里上报
/// `VideoEventType.seek`（当前位置是 `videoElement.currentTime`），
/// better_player 收到后又会把当前 position 再 seek 回去一次。
/// 直播流上浏览器会自己调整 live edge，这个回声会把 currentTime
/// 重新写一次（常常是 0），画面就表现为一帧一帧往回闪。
///
/// 直播不需要 seek（控件对直播也隐藏了进度条），这里把直播 texture
/// 的 seek 请求丢掉，其余调用原样透传。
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
}

/// 安装补丁层（插件注册早于 main，这里覆盖它）。
void installLiveSeekGuard() {
  BetterPlayerPlatform.instance = LiveSeekGuardWeb.instance;
}

/// 登记一个直播地址，后续它的 seek 会被忽略。
void registerLiveUrl(String url) => LiveSeekGuardWeb.registerLiveUrl(url);
