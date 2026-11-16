import 'package:admin/model/order.dart';
import 'package:admin/pages/order/order_data.dart';
import 'package:admin/pages/order/order_list.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return ShadResponsiveBuilder(
      builder: (context, breakpoint) {
        final theme = ShadTheme.of(context);
        final isLarge = breakpoint >= theme.breakpoints.sm;
        final colorTheme = theme.colorScheme;
        final orderModel = OrderData.instance;
        return Scaffold(
          appBar: AppBar(
            scrolledUnderElevation: 0.0,
            title: isLarge
                ? largerInput(context)
                : ShadInput(
                    decoration: ShadDecoration(color: colorTheme.secondary),
                    leading: const Icon(LucideIcons.search, size: 16),
                    placeholder: Text('订单搜索'),
                    trailing: orderAppButton(),
                    onSubmitted: (keyword) {
                      // if (keyword.trim().isEmpty) return;
                      orderModel.fetchOrderByName(keyword.trim());
                    },
                  ),
            // actions: [isLarge ? SizedBox.shrink() : orderAppButton()],
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(48),
              child: OrderStatusFilter(),
            ),
          ),
          body: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: colorTheme.secondary),
            child: OrderList(),
          ),
        );
      },
    );
  }
}

Widget orderAppButton() {
  return Builder(
    builder: (context) {
      final colorTheme = ShadTheme.of(context).colorScheme;
      return Row(
        children: [
          ShadIconButton.ghost(
            foregroundColor: colorTheme.mutedForeground,
            icon: Column(children: [Icon(LucideIcons.filter), Text('筛选')]),
          ),
          ShadIconButton.ghost(
            foregroundColor: colorTheme.mutedForeground,
            icon: Column(children: [Icon(LucideIcons.blocks), Text('管理')]),
          ),
        ],
      );
    },
  );
}

Widget largerInput(BuildContext context) {
  final colorTheme = ShadTheme.of(context).colorScheme;
  final orderModel = OrderData.instance;
  final TextEditingController controller = TextEditingController();
  return ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 500),
    child: SizedBox(
      width: 600,
      child: Row(
        children: [
          Expanded(
            child: ShadInput(
              controller: controller,
              decoration: ShadDecoration(color: colorTheme.secondary),
              placeholder: Text('订单搜索'),
              leading: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    final keyword = controller.text.trim();
                    orderModel.fetchOrderByName(keyword);
                  },
                  // behavior: HitTestBehavior.opaque,
                  child: Icon(
                    LucideIcons.search,
                    color: colorTheme.mutedForeground,
                  ),
                ),
              ),
              onSubmitted: (keyword) {
                // if (keyword.trim().isEmpty) return;
                orderModel.fetchOrderByName(keyword.trim());
              },
            ),
          ),
          SizedBox(width: 10),
          orderAppButton(),
        ],
      ),
    ),
  );
}

class OrderStatusFilter extends StatelessWidget {
  OrderStatusFilter({super.key});

  final ValueNotifier<OrderStatus> selectedStatus = ValueNotifier(OrderStatus.all);
  final _orderModel = OrderData.instance;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: .min,
          children: [
            for (final item in OrderStatus.values.asMap().entries)
              ValueListenableBuilder(
                valueListenable: selectedStatus,
                builder: (context, value, child) {
                  return MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                        width: 70,
                        height: 28,
                        decoration: BoxDecoration(
                          color: item.value.bgColor.withAlpha(item.value == value? 255: 0),
                          border: BoxBorder.all(color: item.value.borderColor),
                          borderRadius: BorderRadius.circular(5),
                          
                        ),
                        child: Center(
                          child: Text(
                            item.value.label,
                            style: TextStyle(color: item.value.textColor),
                          ),
                        ),
                      ),
                      onTap: () {
                        selectedStatus.value = item.value;
                        _orderModel.filterOrderByStatus(item.value);
                      },
                    ),
                  );
                }
              ),
          ],
        ),
      ),
    );
  }
}
