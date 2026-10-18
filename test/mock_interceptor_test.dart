import 'package:admin/config/fetch.dart';
import 'package:admin/config/mock/mock.dart';
import 'package:admin/config/storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // rootBundle 读假数据 asset 需要 binding 先初始化
  TestWidgetsFlutterBinding.ensureInitialized();

  late HttpClientAdapter realAdapter;

  setUpAll(() async {
    // Fetch 的鉴权拦截器依赖 AppStorage，测试环境用 mock 实现初始化
    SharedPreferences.setMockInitialValues({});
    await AppStorage.init();
  });

  setUp(() {
    // Fetch.raw 是全局单例，测试里改动的适配器/拦截器都要还原
    realAdapter = Fetch.raw.httpClientAdapter;
  });

  tearDown(() {
    Fetch.raw.httpClientAdapter = realAdapter;
    Mock.disable();
  });

  test('enable 后命中路由的请求返回本地假数据', () async {
    expect(await Mock.enable(), isTrue);
    expect(Mock.enabled, isTrue);

    final urls = await Fetch.get<List<dynamic>>('/video/all', silent: true);

    expect(urls, hasLength(11));
    expect(urls!.first, 'http://localhost/video/sea.mp4');
  });

  test('enable 会把 asset 里的假数据读进路由表', () async {
    await Mock.enable();

    final data = await Fetch.get<Map<String, dynamic>>('/user/list', silent: true);

    expect(data, isNotNull);
    expect(data, isNotEmpty);
  });

  test('未命中的路由原样放行给底层适配器', () async {
    await Mock.enable();
    // 底层换成假适配器：请求真的落到它上面，说明拦截器没有越权拦截
    final adapter = DioAdapter(dio: Fetch.raw);
    adapter.onGet('/video/detail', (server) => server.reply(200, ['real']));

    final data = await Fetch.get<List<dynamic>>('/video/detail', silent: true);

    expect(data, ['real']);
  });

  test('disable 后拦截器从 Fetch 上摘掉', () async {
    await Mock.enable();
    expect(
      Fetch.raw.interceptors.whereType<MockInterceptor>(),
      hasLength(1),
    );

    Mock.disable();

    expect(Mock.enabled, isFalse);
    expect(Fetch.raw.interceptors.whereType<MockInterceptor>(), isEmpty);
  });

  test('重复 enable 不会挂载多个拦截器', () async {
    expect(await Mock.enable(), isTrue);
    expect(await Mock.enable(), isFalse);
    expect(Fetch.raw.interceptors.whereType<MockInterceptor>(), hasLength(1));
  });
}
