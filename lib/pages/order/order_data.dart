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

  Future<Order> loadOrder() async {
    isReady.value = true;
    late final Order value;
    try {
      value = await getOrder(query);
    } finally {
      isReady.value = false;
    }
    return value;
  }

  Future<Order> loadNextOrder() async {
    query.pageIndex = query.pageIndex + 1;
    return await loadOrder();
  }
  
  Future<Order> loadOrderByName(String name) async {
    query.name = name.trim();
    return await loadOrder();
  }
}


