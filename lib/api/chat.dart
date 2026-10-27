import 'package:admin/config/fetch.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/model/user_info.dart';

/// 拉取用户列表（分页接口第一页）。
///
/// 泛型只能传裸 JSON 类型：Dio 返回的是 `Map<String, dynamic>`，
/// `Fetch` 拆包后是原样强转，写成 `Fetch.get<UserInfo>` 会在运行时抛类型错误，
/// 所以模型解析放在这里做。
Future<List<UserInfo>> getUserInfoList() async {
  // 响应外层是分页结构 { hasMore, list, page, ... }，Fetch 只负责拆包，
  // 泛型写裸 JSON 类型，模型解析统一放在这一层做。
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
