import 'package:admin/config/fetch.dart';

Uri get liveWebSocketUri => Uri.parse('${Fetch.wsBaseUrl}/live/ws');

Future sendLiveMessage(String text) async {
  final normalized = text.trim();
  if (normalized.isEmpty) {
    throw ApiException(-1, '消息不能为空');
  }
  await Fetch.post<Map<String, dynamic>>(
    '/live/send',
    data: {'text': normalized},
  );
}