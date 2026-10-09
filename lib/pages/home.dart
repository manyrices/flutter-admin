import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadResizablePanelGroup(
      axis: Axis.vertical,
      dividerColor: Colors.transparent,
      children: [
        ShadResizablePanel(
          id: 0,
          defaultSize: .1,
          minSize: .1,
          maxSize: .1,
          child: const HeaderNav(),
        ),
        ShadResizablePanel(
          id: 1,
          defaultSize: .9,
          maxSize: .9,
          child: const PageCarousel(),
        ),
      ],
    );
  }
}

class PageCarousel extends ConsumerWidget {
  const PageCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(carouselControllerProvider);
    // 只在挂载时取一次初始页，之后以轮播自身为准，
    // 避免每次翻页都重建 CarouselSlider 的 PageController
    final initialPage = ref.read(pageIndexProvider);

    return CarouselSlider(
      carouselController: controller,
      options: CarouselOptions(
        height: MediaQuery.of(context).size.height,
        viewportFraction: 1.0, // 每个项目占据整个视口
        // aspectRatio: 16/9, // 保持宽高比
        enableInfiniteScroll: true,
        scrollDirection: Axis.horizontal,
        initialPage: initialPage,
        onPageChanged: (index, reason) {
          ref.read(pageIndexProvider.notifier).setIndex(index);
        },
      ),
      items: headNavList.map((item) => item.sourceBuilder).toList(),
    );
  }
}
