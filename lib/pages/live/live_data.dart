import 'dart:async';
import 'dart:convert';

import 'package:admin/api/live.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class LiveModel{
  LiveModel({
    required this.id,
    required this.type,
    required this.senderId,
    required this.timestamp,
    required this.status,
    this.replyToId,
    required this.payload,
  });
  final String id;
  final String type;
  final String senderId;
  final int timestamp;
  final String status;
  final String? replyToId;
  final ({String text}) payload;

  factory LiveModel.fromJson(Map<String, dynamic> json) {
    final payload = (json['payload'] as Map).cast<String, dynamic>();
    return LiveModel(
      id: json['id'] as String,
      type: json['type'] as String,
      senderId: json['senderId'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      // replyToId: json['replyToId'] as String,
      status: json['status'] as String,
      // 记录类型不能由 Map 强转得到，必须显式构造
      payload: (text: payload['text'] as String? ?? ''),
    );
  }
}

class LiveData {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  final ValueNotifier<List<LiveModel>> messages = ValueNotifier([]);
  final ValueNotifier<bool> isReady = ValueNotifier(true);
  void loadMessage() {
    isReady.value = false;
    disconnect();
    try {
      _channel = WebSocketChannel.connect(liveWebSocketUri);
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
    } finally {
      isReady.value = true;
    }
  }

  LiveModel? _decodeMessage(dynamic raw) {
    if (raw is! String) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return LiveModel.fromJson(json["data"]);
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
  void sendMessage(String text, callback) async {
    final normalized = text.trim();
    if (normalized.isEmpty || !isReady.value) return;
    try {
      isReady.value = false;
      await sendLiveMessage(normalized);
      if (callback != null) callback();
    } finally {
      isReady.value = true;
    }
  }
}
