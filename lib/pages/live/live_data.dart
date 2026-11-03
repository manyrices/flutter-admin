import 'dart:async';
import 'dart:convert';

import 'package:admin/api/live.dart';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class LiveModel {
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

  final Duration _minReconnectDelay = Duration(seconds: 1);
  final Duration _maxReconnectDelay = Duration(seconds: 30);
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  int _connectionId = 0;

  void loadMessage() {
    isReady.value = false;
    disconnect();
    try {
      _connect();
    } finally {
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
      channel = WebSocketChannel.connect(liveWebSocketUri);
    } catch (error, stackTrace) {
      debugPrint('live WebSocket 创建失败: $error\n$stackTrace');
      _scheduleReconnect(connectionId);
      return;
    }
    _channel = channel;

    unawaited(
      channel.ready.then(
        (_) {
          if (connectionId != _connectionId) return;
          _reconnectAttempts = 0;
        },
        onError: (Object error) {
          debugPrint('live WebSocket 连接失败: $error');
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
        debugPrint('live WebSocket 异常: $error');
        _scheduleReconnect(connectionId);
      },
      onDone: () {
        debugPrint('live WebSocket 已关闭');
        _scheduleReconnect(connectionId);
      },
      cancelOnError: true,
    );
  }

  void _scheduleReconnect(int connectionId) {
    if (connectionId != _connectionId) return;
    if (_reconnectTimer != null) return;

    final exponent = _reconnectAttempts.clamp(0, 5);
    _reconnectAttempts++;
    final delayMs = _minReconnectDelay.inMilliseconds << exponent;
    final delay = Duration(
      milliseconds: delayMs.clamp(
        _minReconnectDelay.inMilliseconds,
        _maxReconnectDelay.inMilliseconds,
      ),
    );
    debugPrint('LIVE WebSocket ${delay.inSeconds}s 后进行第 $_reconnectAttempts 次重连');
    _reconnectTimer = Timer(delay, (){
      _reconnectTimer = null;
      if (connectionId != _connectionId) return;
      _connect();
    });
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
    _connectionId++;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;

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
