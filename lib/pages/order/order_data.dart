import 'package:admin/api/order.dart';
import 'package:admin/model/order.dart';
import 'package:flutter/widgets.dart';

class OrderData {
  OrderData._();
  static final OrderData instance = OrderData._();
  int _totalPages = 0;
  final OrderQuery _query = OrderQuery(name: '', pageIndex: 1, pageSize: 10);

  final ValueNotifier<bool> isReady = ValueNotifier(false);
  final ValueNotifier<List<OrderElement>> orderList = ValueNotifier([]);

  void initState() async {
    orderList.value = await fetchOrder();
  }

  void dispose() {
    _query.name = '';
    _query.pageIndex = 1;
    _query.pageSize = 10;
    _totalPages = 0;
    orderList.value = [];
    _filterTmp = [];
  }

  Future<List<OrderElement>> fetchOrder() async {
    isReady.value = true;
    late final List<OrderElement> value;
    try {
      final orderValue = await getOrder(_query);
      _totalPages = orderValue.totalPages ?? 0;
      value = orderValue.list;
    } finally {
      isReady.value = false;
    }
    return value;
  }

  List<OrderElement> _filterTmp = [];
  void filterOrderByStatus(OrderStatus status) {
    if (_filterTmp.isEmpty) _filterTmp = [...orderList.value];
    if (status == OrderStatus.all) {
      orderList.value = [..._filterTmp];
    } else {
      orderList.value = _filterTmp
        .where((element) => element.status?.toLowerCase() == status.name)
        .toList();
    }
  }

  void fetchNextOrder() async {
    if (_query.pageIndex >= _totalPages) return;
    _query.pageIndex = _query.pageIndex + 1;
    final value = await fetchOrder();
    orderList.value = [...orderList.value, ...value];
  }

  void fetchOrderByName(String name) async {
    _query.pageIndex = 1;
    _query.name = name.trim();
    orderList.value = [...await fetchOrder()];
  }
}
