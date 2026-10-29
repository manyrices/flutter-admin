import 'dart:async';
import 'dart:convert';

import 'package:admin/api/chat.dart';
import 'package:admin/config/fetch.dart';
import 'package:admin/model/chat.dart';
import 'package:flutter/widgets.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class ChatData {
  ChatData._();
  static final ChatData instance = ChatData._();
  
  ValueNotifier<bool> isReady = ValueNotifier(true);
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  late ChatSession _session;
  ValueNotifier<List<ChatMessage>> messages = ValueNotifier([]); 

  Future<ChatSession> loadSession() async {
    isReady.value = false;
    disconnect();
    _session = await getChatSession();
    isReady.value = true;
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

  void sendTextMessage(String text, VoidCallback callBack) async {
    try {
      isReady.value = false;
      final message = await sendMessage(text);
      messages.value = [message, ...messages.value];
      callBack();
      isReady.value = true;
    } catch(err){
      ApiException(-1, err.toString());
      isReady.value = true;
    }
  }
}