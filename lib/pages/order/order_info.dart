import 'package:admin/model/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OrderInfo extends StatelessWidget {
  const OrderInfo({super.key, required this.order});
  final OrderElement order;
  @override
  Widget build(BuildContext context) {
    return ShadSheet(
      backgroundColor: ShadTheme.of(context).colorScheme.secondary,
      constraints: BoxConstraints(maxWidth: 512),
      child: _goodsDetail(),
    );
  }

  Widget _goodsDetail() {
    return Builder(
      builder: (context) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: colorTheme.primaryForeground,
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
                    Divider(
                      height: 20,
                      thickness: 2,
                      color: colorTheme.secondary,
                    ),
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
                              style: TextStyle(
                                color: colorTheme.secondaryForeground,
                              ),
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
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
