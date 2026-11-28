import 'package:admin/config/fetch.dart';
import 'package:admin/config/storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 模拟 GET http://localhost/video/all 的返回结果
const mockVideoUrls = [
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
];

void main() {
  late DioAdapter adapter;

  setUpAll(() async {
    // Fetch 的鉴权拦截器依赖 AppStorage，测试环境用 mock 实现初始化
    SharedPreferences.setMockInitialValues({});
    await AppStorage.init();
  });

  setUp(() {
    // 拦截 Dio 的 HTTP 适配层，业务代码（Fetch.get）无需任何改动
    adapter = DioAdapter(dio: Fetch.raw);
  });

  test('GET /video/all 返回视频 url 列表', () async {
    adapter.onGet(
      '/video/all',
      (server) => server.reply(200, mockVideoUrls),
    );

    final urls = await Fetch.get<List<dynamic>>('/video/all');

    expect(urls, mockVideoUrls);
    expect(urls, hasLength(11));
    expect(urls!.first, 'http://localhost/video/sea.mp4');
  });

  test('GET /video/all 后端业务码错误时抛出 ApiException', () async {
    adapter.onGet(
      '/video/all',
      (server) => server.reply(200, {'code': 500, 'message': '服务器错误'}),
    );

    await expectLater(
      Fetch.get<List<dynamic>>('/video/all'),
      throwsA(isA<ApiException>()),
    );
  });

  test('GET /video/all HTTP 404 时抛出 ApiException', () async {
    adapter.onGet(
      '/video/all',
      (server) => server.reply(404, {'message': 'not found'}),
    );

    await expectLater(
      Fetch.get<List<dynamic>>('/video/all'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 404),
      ),
    );
  });
}
