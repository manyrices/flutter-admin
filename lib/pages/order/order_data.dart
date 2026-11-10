import 'package:admin/api/order.dart';
import 'package:admin/model/order.dart';
import 'package:flutter/widgets.dart';


class OrderData {
  OrderData._();
  static final OrderData instance = OrderData._();
  
  final QueryQuery query = QueryQuery(
    name: '',
    pageIndex: 1,
    pageSize: 10,
  );

  final ValueNotifier<bool> isReady = ValueNotifier(false);

  Future<Order> fetchOrder() async {
    isReady.value = true;
    late final Order value;
    try {
      value = await getOrder(query);
    } finally {
      isReady.value = false;
    }
    return value;
  }

  Future<Order> fetchNextOrder() async {
    query.pageIndex = query.pageIndex + 1;
    final value = await fetchOrder();
    if (value.list.isEmpty) query.pageIndex -= 1;
    return value;
  }
  
  Future<Order> fetchOrderByName(String name) async {
    query.pageIndex = 1;
    query.name = name.trim();
    return await fetchOrder();
  }
}


