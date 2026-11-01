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

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  late ChatSession _session;
  final ValueNotifier<bool> isReady = ValueNotifier(true);
  final ValueNotifier<List<ChatMessage>> messages = ValueNotifier([]);


  Future<ChatSession> loadSession() async {
    isReady.value = false;
    disconnect();
    try {
      _session = await getChatSession();
      messages.value = _session.messages.reversed.toList();
      _channel = WebSocketChannel.connect(chatWebSocketUri);
      _sub = _channel?.stream.listen(
        (raw) {
          final message = _decodeMessage(raw);
          if (message == null) return;
          messages.value = [message, ...messages.value];
        },
        onError: (Object error, StackTrace stackTrace) =>
            debugPrint('聊天 WebSocket 异常: $error'),
        onDone: () => debugPrint('聊天 WebSocket 已关闭'),
      );
      return _session;
    } finally {
      // 无论加载成功与否都恢复，避免异常时 isReady 永久停在 false
      isReady.value = true;
    }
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
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_channel?.sink.close());
    _channel = null;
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
