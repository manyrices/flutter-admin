import 'package:admin/config/config.dart';
import 'package:admin/widget/navigation.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';


class HomePage extends StatelessWidget {
  const HomePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    final ValueNotifier<int> pageIndex = ValueNotifier(0);

    final controller = CarouselSliderController();
    return ShadResizablePanelGroup(
      axis: Axis.vertical,
      dividerColor: const Color.fromARGB(00, 00, 00, 00),
      children: [
        ShadResizablePanel(
          id: 0,
          defaultSize: .1,
          minSize: .1,
          maxSize: .1,
          child: HeaderNav(controller: controller, pageIndex: pageIndex),
        ),
        ShadResizablePanel(
          id: 1,
          defaultSize: .9,
          maxSize: .9,
          child: PageCarousel(controller: controller, pageIndex: pageIndex)
        ),
      ],
    );
  }
}

class PageCarousel extends StatelessWidget {
  const PageCarousel({
    super.key, 
    required this.controller,
    required this.pageIndex,
  });

  final ValueNotifier<int> pageIndex;
  final CarouselSliderController controller;
  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      carouselController: controller,
      options: CarouselOptions(
        height: MediaQuery.of(context).size.height,
        viewportFraction: 1.0, // 每个项目占据整个视口
        // aspectRatio: 16/9, // 保持宽高比
        enableInfiniteScroll: true,
        scrollDirection: Axis.horizontal,
        onPageChanged:(index, reason) {
          pageIndex.value = index;
        },
      ),
      items: headNavList.map((item)=> item.sourceBuilder).toList()
    );
  }
}
