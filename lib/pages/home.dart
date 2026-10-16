import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 60, child: HeaderNav()),
        Expanded(
          child: Container(
            padding: EdgeInsets.only(left: 20, right: 20),
            child: PageCarousel(),
          ),
        ),
        HomeFooter(),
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;
        return CarouselSlider(
          carouselController: controller,
          options: CarouselOptions(
            height: height,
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
      },
    );
  }
}

class HomeFooter extends StatefulWidget {
  const HomeFooter({super.key});
  @override
  State<HomeFooter> createState() => _HomeFooterState();
}

class _HomeFooterState extends State<HomeFooter> {
  @override
  Widget build(BuildContext context) {
    return ShadResponsiveBuilder(
      builder: (context, breakpoint) {
        if (breakpoint >= ShadTheme.of(context).breakpoints.sm) {
          return SizedBox(height: 20);
        } else {
          return SizedBox(height: 0);
        }
      },
    );
  }
}
