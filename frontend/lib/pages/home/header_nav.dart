import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HeaderNav extends ConsumerWidget {
  const HeaderNav({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const HeaderButton();
  }
}

class HeaderButton extends ConsumerWidget {
  const HeaderButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(carouselControllerProvider);
    final pageIndex = ref.watch(pageIndexProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: .end,
        children: [
          for (final item in headNavList.asMap().entries)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  controller.jumpToPage(item.key);
                  ref.read(pageIndexProvider.notifier).setIndex(item.key);
                },
                child: Container(
                  color: const Color(0x00000000), //设置背景颜色，不然导致点击穿透，没有效果
                  height: double.infinity,
                  width: 80,
                  alignment: Alignment.center,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 100),
                    style: TextStyle(
                      fontSize: pageIndex == item.key ? 24 : 20,
                      color: pageIndex == item.key
                          ? ShadTheme.of(context).colorScheme.foreground
                          : ShadTheme.of(context).colorScheme.mutedForeground,
                    ),
                    child: Text(item.value.name, textAlign: TextAlign.center),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
