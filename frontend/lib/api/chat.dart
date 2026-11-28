import 'package:admin/config/fetch.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/model/global.dart';
import 'package:admin/model/unread_count.dart';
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

/// 获取未读消息数量。
///
/// 接口异常或缺少数据时抛出 [ApiException]。
Future<UnreadCountData> getUnreadCount() async {
  final json = await Fetch.get<Map<String, dynamic>>('/unread/count');
  if (json == null) {
    throw ApiException(-1, '未获取到未读消息数据');
  }

  final response = UnreadCount.fromJson(json);
  final data = response.data;
  if (!response.success || data == null) {
    throw ApiException(-1, '返回消息有误，请联系管理员');
  }
  return data;
}

Future<ResponsePageList<UserInfo>> getUserPageList(PageList data) async {
  final value = await Fetch.post('/users/page',data: {
    'pageIndex': data.pageIndex,
    'pageSize': data.pageSize,
    'nickname': data.nickname
  });
  if (value == null) {
    throw ApiException(-1, '没有用户信息');
  }
  return ResponsePageList.fromJson(value, UserInfo.fromJson);
}