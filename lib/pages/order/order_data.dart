import 'package:admin/api/order.dart';
import 'package:admin/model/order.dart';
import 'package:flutter/widgets.dart';


class OrderData {
  // OrderData._();
  // static final OrderData instance = OrderData._();
  int totalPages = 0;
  final QueryQuery query = QueryQuery(
    name: '',
    pageIndex: 1,
    pageSize: 10,
  );

  final ValueNotifier<bool> isReady = ValueNotifier(false);


  Future<List<OrderElement>> fetchOrder() async {
    isReady.value = true;
    late final List<OrderElement> value;
    try {
      final orderValue = await getOrder(query);
      totalPages = orderValue.totalPages ?? 0;
      value = orderValue.list;
    } finally {
      isReady.value = false;
    }
    return value;
  }

  Future<List<OrderElement>> fetchNextOrder() async {
    if (query.pageIndex >= totalPages) return [];
    query.pageIndex = query.pageIndex + 1;
    final value = await fetchOrder();
    return value;
  }
  
  Future<List<OrderElement>> fetchOrderByName(String name) async {
    query.pageIndex = 1;
    query.name = name.trim();
    return await fetchOrder();
  }
}


