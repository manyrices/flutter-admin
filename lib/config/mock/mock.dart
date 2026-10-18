import 'package:admin/config/fetch.dart';
import 'package:admin/config/mock/mock_api_data.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';



/// 本地假数据拦截器：命中 [mockRoutes] 的请求不发真实网络，直接 resolve 假数据；
/// 未命中的请求原样放行，仍然打真实后端。
class MockInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 用 uri.path 而不是 options.path：baseUrl 拼好之后前者才是最终路径
    final path = options.uri.path;
    final mock = mockRoutes[path];

    if (mock == null) {
      debugPrint('[Mock] 未命中，放行真实请求: ${options.method} $path');
      handler.next(options);
      return;
    }

    debugPrint('[Mock] 命中 ${options.method} $path');
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: mock,
      ),
    );
  }
}

/// 假数据总开关。
///
/// [enable] 只在 kDebugMode 下真正挂载拦截器，release 包里调用它是空操作，
/// 假数据不会漏进生产包。
class Mock {
  Mock._();

  static MockInterceptor? _interceptor;

  static bool get enabled => _interceptor != null;

  /// 把假数据拦截器挂到 [Fetch] 上，返回是否挂载成功。
  ///
  /// 挂载前会先读一次假数据 asset（[loadMockRoutes]），所以是异步的。
  static Future<bool> enable() async {
    if (!kDebugMode || _interceptor != null) return false;

    try {
      await loadMockRoutes();
    } catch (e) {
      // 读不到 asset 不该拦住调试：退化成只有内联路由
      debugPrint('[Mock] 读取 $userListAsset 失败，仅启用内联路由: $e');
    }

    final interceptor = MockInterceptor();
    // 插到最前面：假数据请求没必要再走鉴权等后续拦截器
    Fetch.raw.interceptors.insert(0, interceptor);
    _interceptor = interceptor;
    debugPrint('[Mock] 已启用本地假数据，共 ${mockRoutes.length} 条路由');
    return true;
  }

  /// 摘掉假数据拦截器，恢复真实网络请求。
  static void disable() {
    final interceptor = _interceptor;
    if (interceptor == null) return;

    Fetch.raw.interceptors.remove(interceptor);
    _interceptor = null;
    debugPrint('[Mock] 已关闭本地假数据');
  }
}
