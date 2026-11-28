import 'package:admin/model/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OrderSheet extends StatelessWidget {
  const OrderSheet({super.key, required this.order});
  final OrderElement order;
  @override
  Widget build(BuildContext context) {
    return ShadSheet(
      padding: EdgeInsets.fromLTRB(0, 20, 0, 0),
      scrollable: false,
      backgroundColor: ShadTheme.of(context).colorScheme.secondary,
      constraints: BoxConstraints(maxWidth: 512),
      child: OrderInfo(order: order),
    );
  }
}

class OrderScaffold extends StatelessWidget {
  const OrderScaffold({super.key, required this.order});
  final OrderElement order;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
      ),
      body: Container(
        color: ShadTheme.of(context).colorScheme.secondary,
        child: OrderInfo(order: order,)),
    );
  }
}

class OrderInfo extends StatelessWidget {
  const OrderInfo({super.key, required this.order});
  final OrderElement order;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [_orderStatus(), _orderDetail(), _orderSummary()],
              ),
            ),
          ),
        ),
        _orderNav(),
      ],
    );
  }

  Widget _orderNav() {
    return Builder(
      builder: (context) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        return Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colorTheme.primaryForeground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06), // 非常淡
                blurRadius: 16, // 大模糊 = 弥散
                offset: const Offset(0, 4), // 轻微下移
                spreadRadius: -2, // 负扩散让边缘收窄，更"贴地"
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              ShadButton.ghost(
                child: Icon(LucideIcons.headset),
                onPressed: () {
                  print(order.customer?.name);
                },
              ),
              Row(
                children: [
                  ShadButton.secondary(
                    size: ShadButtonSize.sm,
                    child: Text('查看物流'),
                  ),
                  SizedBox(width: 10,),
                  ShadButton.secondary(
                    size: ShadButtonSize.sm,
                    child: Text('申请售后'),
                  ),
                  SizedBox(width: 10,),
                  ShadButton(
                    size: ShadButtonSize.sm,
                    backgroundColor: Colors.orangeAccent,
                    hoverBackgroundColor: Colors.orange,
                    child: Text('再买一单'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _orderSummary() {
    return Builder(
      builder: (context) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        return Container(
          margin: EdgeInsets.symmetric(vertical: 10),
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: colorTheme.primaryForeground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06), // 非常淡
                blurRadius: 16, // 大模糊 = 弥散
                offset: const Offset(0, 4), // 轻微下移
                spreadRadius: -2, // 负扩散让边缘收窄，更"贴地"
              ),
            ],
          ),
          child: Column(
            children: [
              for (final item in order.getSummary().entries)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(item.key),
                      Text(
                        item.value,
                        style: TextStyle(color: colorTheme.primary),
                      ),
                    ],
                  ),
                ),
              Divider(height: 20, thickness: 2, color: colorTheme.secondary),
              for (final item in order.getDeliver().entries)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Text(item.key),
                      Text(
                        item.value,
                        style: TextStyle(color: colorTheme.primary),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _orderStatus() {
    final status = OrderStatus.fromString(order.status);
    return Container(
      height: 40,
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        // border: Border.all(color: status.borderColor),
        borderRadius: BorderRadius.circular(6),
        color: status.bgColor,
      ),
      child: Center(
        child: Text(
          "订单${status.label}",
          style: TextStyle(fontSize: 20, color: status.textColor),
        ),
      ),
    );
  }

  Widget _orderPrice() {
    final amountMap = order.amount?.toChnJson() ?? {};
    return Builder(
      builder: (context) {
        return Column(
          children: [
            for (final item in amountMap.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(item.key),
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 16,
                        color: ShadTheme.of(context).colorScheme.primary,
                        fontWeight: FontWeight(580),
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

  Widget _orderDetail() {
    return Builder(
      builder: (context) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: colorTheme.primaryForeground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .06), // 非常淡
                blurRadius: 16, // 大模糊 = 弥散
                offset: const Offset(0, 4), // 轻微下移
                spreadRadius: -2, // 负扩散让边缘收窄，更"贴地"
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            mainAxisAlignment: .start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: SvgPicture.network(
                      order.shop?.logo ?? '',
                      width: 25.0,
                      height: 25.0,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(order.shop?.name ?? '未知店铺'),
                ],
              ),
              Divider(height: 20, thickness: 2, color: colorTheme.secondary),
              for (final item in order.items)
                SizedBox(
                  height: 120,
                  child: LayoutGrid(
                    areas: '''
                        img name price
                        img spec  num
                      ''',
                    columnSizes: [1.fr, 2.fr, 1.fr],
                    rowSizes: [auto, 1.fr],
                    columnGap: 10,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SvgPicture.network(item.imageUrl ?? ''),
                      ).inGridArea('img'),
                      Text(
                        item.name ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight(580),
                          color: colorTheme.primary,
                        ),
                      ).inGridArea('name'),
                      Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          "￥${item.totalPrice ?? '0'}",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight(580),
                            color: colorTheme.primary,
                          ),
                        ),
                      ).inGridArea('price'),
                      Text(
                        item.spec ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colorTheme.secondaryForeground),
                      ).inGridArea('spec'),
                      Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          "x${item.quantity ?? '1'}",
                          style: TextStyle(
                            color: colorTheme.secondaryForeground,
                          ),
                        ),
                      ).inGridArea('num'),
                    ],
                  ),
                ),
              _orderPrice(),
            ],
          ),
        );
      },
    );
  }
}
