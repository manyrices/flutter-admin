import 'package:admin/model/order.dart';
import 'package:admin/pages/order/order_data.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OrderList extends StatefulWidget {
  const OrderList({super.key});

  @override
  State<OrderList> createState() {
    return _OrderListState();
  }
}

class _OrderListState extends State<OrderList> {
  late Future<Order> _orderData;
  final _orderModel = OrderData.instance;

  void _reload() {
    setState(() => _orderData = _orderModel.fetchOrder());
  }

  @override
  void initState() {
    super.initState();
    _orderData = _orderModel.fetchOrder();
  }

  @override
  Widget build(BuildContext context) {
    return gridPanel(_orderData);
  }

  Widget gridPanel(Future<Order> orders) {
    return FutureBuilder(
      future: orders,
      builder: (context, snapshot) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return FeedPlaceholder(text: '列表加载失败', onRetry: _reload);
        }
        final orderList = snapshot.requireData.list;
        if (orderList.isEmpty) {
          return FeedPlaceholder(text: '暂无数据', onRetry: _reload);
        }
        return GridView.builder(
          // 避免和页面里其他滚动视图争用 PrimaryScrollController
          primary: false,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.8,
          ),
          itemCount: orderList.length,
          itemBuilder: (context, index) {
            final item = orderList[index];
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
                              ShadAvatar(item.shop?.logo ?? '', size: Size(25, 25)),
                              SizedBox(width: 10),
                              Text(item.shop?.name ?? '未知店铺'),
                            ],
                          ),
                          
                        ],
                      ),
                      Divider(
                        height: 20,
                        thickness: 2,
                        color: colorTheme.secondary,
                      ),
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
      },
    );
  }
}

Widget orderInfo(OrderElement data) {
  final isMulti = data.items.length > 1;
  return FractionallySizedBox(heightFactor: 0.8, child: isMulti? multiGoods(data) : singleGoods(data));
}

Widget multiGoods(OrderElement data) {
  final sumQuantity = data.items.map((e) => e.quantity ?? 0,).fold(0, (sum, val)=> sum + val);
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Row(
        crossAxisAlignment: .end,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(data.items[0].imageUrl ?? ''),
          ),
          SizedBox(width: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(data.items[1].imageUrl ?? ''),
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
                  style: TextStyle(
                    color: colorTheme.secondaryForeground,
                  ),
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
            child: Image.network(data.items[0].imageUrl ?? ''),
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
