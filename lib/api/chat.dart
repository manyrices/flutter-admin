import 'package:admin/config/fetch.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/model/user_info.dart';

Future<List<UserInfo>> getUserInfoList() async {
  final list = await Fetch.get<List<dynamic>>('/users/raw');
  if (list == null) {
    throw ApiException(-1, '用户信息为空');
  }
  return list.whereType<Map<String, dynamic>>().map(UserInfo.fromJson).toList();
}

Future<ChatSession> getChatSession() async {
  final session = await Fetch.get<Map<String, dynamic>>('/chat/raw');
  if (session == null) throw ApiException(-1, '没有对话信息');
  return ChatSession.fromJson(session);
}

/// 聊天实时消息 WebSocket 地址，与 HTTP 接口共用 host。
Uri get chatWebSocketUri => Uri.parse('${Fetch.wsBaseUrl}/chat/ws');

Future<ChatMessage> sendChatMessage(String text) async {
  final normalized = text.trim();
  if (normalized.isEmpty) {
    throw ApiException(-1, '消息不能为空');
  }
  final json = await Fetch.post<Map<String, dynamic>>(
    '/chat/send',
    data: {'text': normalized},
  );
  if (json == null) throw ApiException(-1, '没有返回信息');
  return ChatMessage.fromJson(json);
}
