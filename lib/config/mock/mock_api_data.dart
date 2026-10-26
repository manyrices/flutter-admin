import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 调试期本地假数据：接口路径 -> 响应体。
///
/// 值直接写 data 的内容，不要再包一层 `{code, message, data}`——
/// [Fetch] 拆包时发现没有 `code` 字段就会把它原样当 data 返回。
///
/// 手写的短路由内联在这里；体积大的假数据放 asset，见 [assetMockRoutes]。
const Map<String, Object?> inlineMockRoutes = {
  '/video/all': [
    'http://localhost/video/sea.mp4',
    'http://localhost/video/16.9.mp4',
    'http://localhost/video/animation.mp4',
    'http://localhost/video/car.mp4',
    'http://localhost/video/cat.mp4',
    'http://localhost/video/city.mp4',
    'http://localhost/video/forest.mp4',
    'http://localhost/video/game.mp4',
    'http://localhost/video/grassland.mp4',
    'http://localhost/video/market.mp4',
    'http://localhost/video/song.mp4',
  ],
};

/// 文件类路由：接口路径 -> 假数据 asset 路径（需在 pubspec.yaml 的 assets 里声明）。
///
/// 用 asset 而不是 `File`：不受启动时工作目录影响，Web 端也能跑。
/// 新增一条 asset 路由只需在这里加一行，[loadMockRoutes] 会自动加载。
const Map<String, String> assetMockRoutes = {
  '/user/info/list': 'assets/mock/user_list_data.json',
  '/chat/message': 'assets/mock/chat_message_data.json',
};

/// 当前生效的假数据表 = 内联路由 + asset 路由。
///
/// asset 是异步读的，所以初始值只有内联部分，[loadMockRoutes] 之后才是完整的。
/// 不要直接读它，走 [mockRoutes] 取值。
Map<String, Object?> mockRoutes = inlineMockRoutes;

/// 并行读取所有 asset，把文件类路由并进 [mockRoutes]。启动时调用一次即可。
///
/// 单个 asset 读失败只跳过对应的路由，不影响其他路由和内联部分。
Future<void> loadMockRoutes() async {
  final loaded = await Future.wait(
    assetMockRoutes.entries.map((entry) async {
      try {
        final jsonString = await rootBundle.loadString(entry.value);
        return MapEntry<String, Object?>(entry.key, jsonDecode(jsonString));
      } catch (e) {
        debugPrint('[Mock] 读取 ${entry.value} 失败，跳过 ${entry.key}: $e');
        return null;
      }
    }),
  );

  mockRoutes = {
    ...inlineMockRoutes,
    for (final entry in loaded)
      if (entry != null) entry.key: entry.value,
  };
}
