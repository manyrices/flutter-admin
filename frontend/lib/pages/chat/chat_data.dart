import 'dart:async';
import 'dart:convert';

import 'package:admin/api/chat.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/widget/message.dart';
import 'package:flutter/widgets.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ChatData {
  ChatData._();
  static final ChatData instance = ChatData._();

  /// 重连退避区间：首次 1s，之后翻倍，最长 30s。
  static const Duration _minReconnectDelay = Duration(seconds: 1);
  static const Duration _maxReconnectDelay = Duration(seconds: 30);

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;

  /// 每次连接递增；旧连接的 onError/onDone 回调据此判断自己是否已过期，
  /// 避免主动断开或重连后仍触发一次多余的定时器。
  int _connectionId = 0;



  late ChatSession _session;
  final ValueNotifier<bool> isReady = ValueNotifier(true);
  final ValueNotifier<List<ChatMessage>> messages = ValueNotifier([]);


  Future<ChatSession> loadSession() async {
    isReady.value = false;
    disconnect();
    try {
      _session = await getChatSession();
      messages.value = _session.messages.reversed.toList();
      _connect();
      return _session;
    } finally {
      // 无论加载成功与否都恢复，避免异常时 isReady 永久停在 false
      isReady.value = true;
    }
  }

  void _connect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    final connectionId = ++_connectionId;
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_channel?.sink.close());
    _channel = null;

    final WebSocketChannel channel;
    try {
      channel = WebSocketChannel.connect(chatWebSocketUri);
    } catch (error, stackTrace) {
      debugPrint('聊天 WebSocket 创建失败: $error\n$stackTrace');
      _scheduleReconnect(connectionId);
      return;
    }
    _channel = channel;

    // 连接真正建立后才重置退避，连接失败时继续按指数退避重试。
    unawaited(
      channel.ready.then(
        (_) {
          if (connectionId != _connectionId) return;
          _reconnectAttempts = 0;
        },
        onError: (Object error) {
          debugPrint('聊天 WebSocket 连接失败: $error');
          _scheduleReconnect(connectionId);
        },
      ),
    );

    _sub = channel.stream.listen(
      (raw) {
        final message = _decodeMessage(raw);
        if (message == null) return;
        messages.value = [message, ...messages.value];
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('聊天 WebSocket 异常: $error');
        _scheduleReconnect(connectionId);
      },
      onDone: () {
        debugPrint('聊天 WebSocket 已关闭');
        _scheduleReconnect(connectionId);
      },
      cancelOnError: true,
    );
  }

  void _scheduleReconnect(int connectionId) {
    // 过期连接的回调、主动断开、以及已有待执行的重连都直接忽略
    if (connectionId != _connectionId) return;
    if ( _reconnectTimer != null) return;

    final exponent = _reconnectAttempts.clamp(0, 5);
    _reconnectAttempts++;
    final delayMs = _minReconnectDelay.inMilliseconds << exponent;
    final delay = Duration(
      milliseconds: delayMs.clamp(
        _minReconnectDelay.inMilliseconds,
        _maxReconnectDelay.inMilliseconds,
      ),
    );
    debugPrint('聊天 WebSocket ${delay.inSeconds}s 后进行第 $_reconnectAttempts 次重连');
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      if (connectionId != _connectionId) return;
      _connect();
    });
  }

  ChatMessage? _decodeMessage(dynamic raw) {
    if (raw is! String) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return ChatMessage.fromJson(json["data"]);
    } catch (error) {
      debugPrint('忽略无法解析的聊天消息: $error');
      return null;
    }
  }

  void disconnect() {
    _connectionId++; // 让旧连接尚未触发的回调失效
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_channel?.sink.close());
    _channel = null;
    messages.value = [];
  }
  void sendMessage(String text, VoidCallback? callBack) async {
    final normalized = text.trim();
    // 检查与置位之间不能有 await，否则并发调用会同时通过
    if (normalized.isEmpty || !isReady.value) return;
    isReady.value = false;
    try {
      final message = await sendChatMessage(normalized);
      messages.value = [message, ...messages.value];
      if (callBack != null) callBack();
    } catch (error, stackTrace) {
      // Fetch 已通过 Message.error 提示用户，这里记录完整错误避免被静默吞掉；
      // 输入框未被清空，用户可直接重试
      Message.tip('发送消息失败');
      debugPrint('发送消息失败: $error\n$stackTrace');
    } finally {
      isReady.value = true;
    }
  }
}
