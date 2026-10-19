import 'dart:convert';

import 'package:flutter/services.dart';

/// 调试期本地假数据：接口路径 -> 响应体。
///
/// 值直接写 data 的内容，不要再包一层 `{code, message, data}`——
/// [Fetch] 拆包时发现没有 `code` 字段就会把它原样当 data 返回。
///
/// 手写的短路由内联在这里；体积大的假数据放 asset，见 [userListAsset]。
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

/// 用户列表假数据，声明在 pubspec.yaml 的 assets 里。
///
/// 用 asset 而不是 `File`：不受启动时工作目录影响，Web 端也能跑。
const String userListAsset = 'assets/mock/user_list_data.json';

/// 当前生效的假数据表 = 内联路由 + asset 路由。
///
/// asset 是异步读的，所以初始值只有内联部分，[loadMockRoutes] 之后才是完整的。
/// 不要直接读它，走 [mockRoutes] 取值。
Map<String, Object?> mockRoutes = inlineMockRoutes;

/// 读一次 asset，把文件类路由并进 [mockRoutes]。启动时调用一次即可。
Future<void> loadMockRoutes() async {
  final jsonString = await rootBundle.loadString(userListAsset);
  mockRoutes = {
    ...inlineMockRoutes,
    '/user/message': jsonDecode(jsonString),
  };
}
