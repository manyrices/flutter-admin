import 'package:admin/pages/order/order_list.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OrderPage extends StatelessWidget {
  const OrderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    return ShadResponsiveBuilder(
      builder: (context, breakpoint) {
        final theme = ShadTheme.of(context);
        final isLarge = breakpoint >= theme.breakpoints.sm;
        final colorTheme = theme.colorScheme;
        return Scaffold(
          appBar: AppBar(
            scrolledUnderElevation: 0.0,
            title: isLarge
                ? largerInput(context, controller)
                : ShadInput(
                    decoration: ShadDecoration(color: colorTheme.secondary),
                    leading: const Icon(LucideIcons.search, size: 16),
                    controller: controller,
                    placeholder: Text('订单搜索'),
                    trailing: orderAppButton(),
                  ),
            // actions: [isLarge ? SizedBox.shrink() : orderAppButton()],
          ),
          body: Container(
            padding: EdgeInsets.all(10),
            // decoration: BoxDecoration(
            //   color: colorTheme.secondary
            // ),
            child: OrderList())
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

Widget largerInput(BuildContext context, TextEditingController controller) {
  final colorTheme = ShadTheme.of(context).colorScheme;
  return ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 500),
    child: SizedBox(
      width: 600,
      child: Row(
        children: [
          Expanded(
            child: ShadInput(
              decoration: ShadDecoration(color: colorTheme.secondary),
              controller: controller,
              placeholder: Text('订单搜索'),
              leading: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  // behavior: HitTestBehavior.opaque,
                  child: Icon(
                    LucideIcons.search,
                    color: colorTheme.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
          orderAppButton(),
        ],
      ),
    ),
  );
}
