import 'package:admin/config/fetch.dart';
import 'package:admin/model/order.dart';

Future<Order> getOrder(OrderQuery data) async {
  final json = await Fetch.post<Map<String, dynamic>>('/order', data: {
    'pageIndex': data.pageIndex,
    'pageSize': data.pageSize,
    'name': data.name,
  });
  if (json == null) {
    throw ApiException(-1, '未获取到未读消息数据');
  }
  return Order.fromJson(json);
}