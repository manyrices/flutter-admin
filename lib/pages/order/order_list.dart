import 'package:admin/model/order.dart';
import 'package:admin/pages/order/order_data.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

class OrderList extends StatefulWidget {
  const OrderList({super.key});

  @override
  State<OrderList> createState() {
    return _OrderListState();
  }
}

class _OrderListState extends State<OrderList> {
  late Future<List<OrderElement>> _orderData;
  List<OrderElement> _moreOrderData = [];
  final _orderModel = OrderData();

  void _reload() {
    setState(() {
      _orderModel.query.pageIndex = 1;
      _orderData = _orderModel.fetchOrder();
    });
  }

  void _loadMore() async {
    final newVal = await _orderModel.fetchNextOrder();
    if (newVal.isEmpty) return;
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _moreOrderData = [..._moreOrderData, ...newVal];
    });
  }

  @override
  void initState() {
    super.initState();
    _orderData = _orderModel.fetchOrder();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _orderData,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return FeedPlaceholder(text: '列表加载失败', onRetry: _reload);
        }
        final List<OrderElement> orderList = [
          ...?snapshot.data,
          ..._moreOrderData,
        ];
        if (orderList.isEmpty) {
          return FeedPlaceholder(text: '暂无数据', onRetry: _reload);
        }
        return ShadResponsiveBuilder(
          builder: (context, breakpoint) {
            if (breakpoint >= ShadTheme.of(context).breakpoints.lg) {
              return gridPanel(orderList);
            } else {
              return listPanel(orderList);
            }
          },
        );
      },
    );
  }

  Widget widgetForLoad() {
    return VisibilityDetector(
      key: Key('my-widget-key'),
      onVisibilityChanged: (_) {
        _loadMore();
      },
      child: SizedBox.square(dimension: 20),
    );
  }

  Widget gridPanel(List<OrderElement> orderList) {
    return GridView.builder(
      // 避免和页面里其他滚动视图争用 PrimaryScrollController
      primary: false,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.8,
      ),
      itemCount: orderList.length + 1,
      itemBuilder: (context, index) {
        if (index == orderList.length) {
          return widgetForLoad();
        }
        final item = orderList[index];
        return orderCard(item);
      },
    );
  }

  Widget listPanel(List<OrderElement> orderList) {
    return ListView.separated(
      itemCount: orderList.length + 1,
      itemBuilder: ((context, index) {
        if (index == orderList.length) {
          return widgetForLoad();
        }
        final item = orderList[index];
        // 垂直列表的 item 高度约束是无限的,而卡片里的 Column 用了 Expanded,
        // 必须给一个确定高度,否则报 "non-zero flex but unbounded" 错误
        return SizedBox(height: 200, child: orderCard(item));
      }),
      separatorBuilder: (_, _) => SizedBox(height: 10),
    );
  }
}

Widget orderCard(OrderElement item) {
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Card(
        clipBehavior: .hardEdge,
        child: InkWell(
          splashColor: Colors.blue.withAlpha(30),
          onTap: () {
            print('hello');
          },
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisAlignment: .start,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: .center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: SvgPicture.network(
                            item.shop?.logo ?? '',
                            width: 25.0,
                            height: 25.0,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(item.shop?.name ?? '未知店铺'),
                      ],
                    ),
                  ],
                ),
                Divider(height: 20, thickness: 2, color: colorTheme.secondary),
                Expanded(flex: 4, child: orderInfo(item)),
                Expanded(
                  flex: 1,
                  child: Row(
                    mainAxisAlignment: .end,
                    children: [
                      ShadButton.secondary(
                        size: ShadButtonSize.sm,
                        child: Text('查看物流'),
                      ),
                      SizedBox(width: 10),
                      ShadButton(
                        size: ShadButtonSize.sm,
                        backgroundColor: Colors.orangeAccent,
                        hoverBackgroundColor: Colors.orange,
                        child: Text('再买一单'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

Widget orderInfo(OrderElement data) {
  final isMulti = data.items.length > 1;
  return FractionallySizedBox(
    heightFactor: 0.8,
    child: isMulti ? multiGoods(data) : singleGoods(data),
  );
}

Widget multiGoods(OrderElement data) {
  final sumQuantity = data.items
      .map((e) => e.quantity ?? 0)
      .fold(0, (sum, val) => sum + val);
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Row(
        crossAxisAlignment: .end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SvgPicture.network(data.items[0].imageUrl ?? ''),
          ),
          SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SvgPicture.network(data.items[1].imageUrl ?? ''),
          ),
          SizedBox(width: 10),
          Text('...'),
          Expanded(
            child: Column(
              crossAxisAlignment: .end,
              children: [
                Text(
                  "￥${data.amount?.total ?? '0'}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight(580),
                    color: colorTheme.primary,
                  ),
                ),
                Text(
                  "共$sumQuantity件",
                  style: TextStyle(color: colorTheme.secondaryForeground),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

Widget singleGoods(OrderElement data) {
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SvgPicture.network(data.items[0].imageUrl ?? ''),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        data.items[0].name ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight(580),
                          color: colorTheme.primary,
                        ),
                      ),
                    ),
                    Text(
                      "￥${data.amount?.total ?? '0'}",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight(580),
                        color: colorTheme.primary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        data.items[0].spec ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colorTheme.secondaryForeground),
                      ),
                    ),
                    Text(
                      "x${data.items[0].quantity ?? '1'}",
                      style: TextStyle(color: colorTheme.secondaryForeground),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
