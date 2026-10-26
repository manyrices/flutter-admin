import 'package:admin/config/fetch.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/model/user_info.dart';

/// 拉取当前登录用户的资料。
///
/// 泛型只能传裸 JSON 类型：Dio 返回的是 `Map<String, dynamic>`，
/// `Fetch` 拆包后是原样强转，写成 `Fetch.get<UserInfo>` 会在运行时抛类型错误，
/// 所以模型解析放在这里做。
Future<List<UserInfo>> getUserInfoList() async {
  // 泛型只能写 List<dynamic>：jsonDecode 出来的就是这个类型，
  // 写成 List<Map<String, dynamic>> 会在 Fetch 拆包强转时抛类型错误。
  final list = await Fetch.get<List<dynamic>>('/user/info/list');
  if (list == null) {
    throw ApiException(-1, '用户信息为空');
  }
  return list.whereType<Map<String, dynamic>>().map(UserInfo.fromJson).toList();
}

Future<ChatSession> getChatSession() async {
  final session = await Fetch.get<Map<String, dynamic>>('/chat/message');
  if (session == null) throw ApiException(-1, '没有对话信息');
  return ChatSession.fromJson(session);
}
