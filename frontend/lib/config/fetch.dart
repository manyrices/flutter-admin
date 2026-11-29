import 'package:admin/config/routes.dart';
import 'package:admin/config/storage.dart';
import 'package:admin/config/store.dart';
import 'package:admin/pages/user/sign.dart';
import 'package:admin/widget/message.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

/// 统一响应结构。后端返回 { code, message, data } 时在此拆包
class ApiResult<T> {
  ApiResult({required this.code, required this.message, this.data});

  final int code;
  final String message;
  final T? data;

  bool get success => code == 0 || code == 200;
}

/// 业务异常，code 为后端业务码或 HTTP 状态码
class ApiException implements Exception {
  ApiException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'ApiException($code): $message';
}

/// 全局 HTTP 客户端。用法：Fetch.get('/user/info')
class Fetch {
  Fetch._();

  /// 编译时通过 `--dart-define=API_BASE_URL=...` 指定；默认指向本地后端。
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3000/api',
  );

  /// WebSocket 地址，由 [baseUrl] 推导（http -> ws，https -> wss）
  static String get wsBaseUrl => baseUrl.replaceFirst('http', 'ws');

  static final Dio _dio =
      Dio(
          BaseOptions(
            baseUrl: baseUrl,
            // 云托管缩容到 0 后，首个请求需要唤醒实例，给足冷启动时间
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 20),
            responseType: ResponseType.json,
          ),
        )
        ..interceptors.addAll([
          _AuthInterceptor(),
          // LogInterceptor(requestBody: true, responseBody: true),
        ]);

  /// 重新请求次数上限（含首次请求）与退避间隔
  static const int _maxAttempts = 3;
  static const List<Duration> _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 3),
  ];

  /// 预热用的独立客户端：不挂登录拦截器，启动时静默探活，
  /// 把云托管冷启动的几秒到几十秒藏在页面加载阶段。
  static final Dio _warmupDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.plain,
    ),
  );

  static Future<void>? _warmupFuture;

  /// 启动时调用一次即可；重复调用复用同一个 Future。
  static Future<void> warmUp() => _warmupFuture ??= _doWarmUp();

  static Future<void> _doWarmUp() async {
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (DateTime.now().isBefore(deadline)) {
      try {
        final res = await _warmupDio.get<dynamic>('/unread/count');
        if (res.statusCode == 200) return;
      } catch (_) {
        // 冷启动期间连接超时/503 都是预期内，继续重试
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
  }

  /// 原始 Dio 实例，需要流、下载等特殊场景时使用
  static Dio get raw => _dio;

  static Future<T?> get<T>(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
    bool silent = false,
  }) => _request<T>(
    () => _dio.get(path, queryParameters: query, options: options),
    silent: silent,
    idempotent: true,
  );
  static Future<T?> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? query,
    Options? options,
    bool silent = false,
  }) => _request<T>(
    () => _dio.post(path, data: data, queryParameters: query, options: options),
    silent: silent,
  );

  static Future<T?> put<T>(
    String path, {
    dynamic data,
    Options? options,
    bool silent = false,
  }) => _request<T>(
    () => _dio.put(path, data: data, options: options),
    silent: silent,
  );

  static Future<T?> delete<T>(
    String path, {
    dynamic data,
    Options? options,
    bool silent = false,
  }) => _request<T>(
    () => _dio.delete(path, data: data, options: options),
    silent: silent,
  );

  static Future<T?> _request<T>(
    Future<Response> Function() call, {
    bool silent = false,
    bool idempotent = false,
  }) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final res = await call();
        final result = _unwrap<T>(res.data);
        if (!result.success) {
          throw ApiException(result.code, result.message);
        }
        return result.data;
      } on ApiException catch (e) {
        if (!silent) Message.error(e.message);
        rethrow;
      } on DioException catch (e) {
        // 冷启动/网关未就绪时自动重试，避免首次访问直接失败。
        // 非幂等请求只在“连接都没建立”时重试，防止重复提交。
        if (attempt < _maxAttempts - 1 && _shouldRetry(e, idempotent)) {
          await Future<void>.delayed(_retryDelays[attempt]);
          continue;
        }
        final apiError = _toApiException(e);
        if (!silent) Message.error(apiError.message);
        throw apiError;
      } catch (error) {
        if (!silent) Message.error('请求异常: $error');
        throw ApiException(-1, error.toString());
      }
    }
  }

  /// 这些错误代表请求还没被后端处理，重试是安全的。
  static bool _shouldRetry(DioException e, bool idempotent) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.receiveTimeout:
        return idempotent;
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode ?? 0;
        // 502/503/504 通常是网关在实例启动期间的临时响应
        return status == 502 || status == 503 || status == 504;
      default:
        return false;
    }
  }

  /// 拆包后端统一结构；若返回的不是该结构，则原样作为 data 返回
  static ApiResult<T> _unwrap<T>(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('code')) {
      return ApiResult<T>(
        code: body['code'] is int ? body['code'] as int : -1,
        message: body['message']?.toString() ?? '',
        data: body['data'] as T?,
      );
    }
    return ApiResult<T>(code: 200, message: 'ok', data: body as T?);
  }

  static ApiException _toApiException(DioException e) {
    // 拦截器里主动 reject 的业务异常原样抛出
    final err = e.error;
    if (err is ApiException) return err;

    final status = e.response?.statusCode ?? -1;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => '网络超时，请稍后重试',
      DioExceptionType.connectionError => '网络连接失败，请检查网络',
      DioExceptionType.cancel => '请求已取消',
      _ => '请求失败($status)',
    };
    return ApiException(status, message);
  }
}

/// 请求拦截器：自动携带 token；未登录自动弹登录框；401 时清登录态
class _AuthInterceptor extends Interceptor {
  static const _tokenKey = 'token';
  static Future<void>? _blockFuture;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = AppStorage.getString(_tokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    debugPrint(isLogin.value.toString());
    if (isLogin.value) {
      handler.next(options);
      return;
    }
    final context = appRouter.routerDelegate.navigatorKey.currentContext;
    if (context == null) return;
    try {
      //??= 最适合三类场景：
      // 懒初始化：_client ??= HttpClient()
      // 缓存/记忆化：_cache ??= await load()
      // 并发去重（single-flight）：_future ??= doWork().whenComplete(() => _future = null)
      _blockFuture ??= showSignDialog(context).whenComplete(() {
        _blockFuture = null;
      });
      await _blockFuture;
    } catch (e) {
      handler.reject(
        DioException(requestOptions: options, error: ApiException(401, '未登录')),
      );
    }
    if (isLogin.value) handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final body = response.data;
    // 业务码非成功时直接走错误分支，由 Fetch._request 统一抛出
    if (body is Map<String, dynamic> &&
        body.containsKey('code') &&
        body['code'] != 0 &&
        body['code'] != 200) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: ApiException(
            body['code'] is int ? body['code'] as int : -1,
            body['message']?.toString() ?? '业务错误',
          ),
        ),
      );
      return;
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // 登录失效：清除 token，此处可再补充跳转登录页的逻辑
      AppStorage.remove(_tokenKey);
    }
    handler.next(err);
  }
}
