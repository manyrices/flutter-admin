import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 推荐页的滚轮翻页依赖一个不显眼的前提：
/// [Listener] 必须挂在 item 内部（也就是 PageView 的 Scrollable 之下）。
/// Scrollable 自己也会处理滚轮，而 PointerSignalResolver 是"最内层先注册者胜出"，
/// 挂在外层会被它吃掉，滚轮只会滚一小段再被 PageScrollPhysics 吸回原页。
///
/// 这个文件把该前提钉住：Flutter 或 carousel_slider 升级后如果派发顺序变了，
/// 滚轮翻页会静默失效，这里会红。
void main() {
  const viewportHeight = 600.0;

  /// 滚轮监听。挂里挂外由调用方决定。
  Widget wheelListener({
    required Widget child,
    required CarouselSliderController controller,
  }) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerSignal: (event) {
        if (event is! PointerScrollEvent) return;
        final delta = event.scrollDelta.dy;
        if (delta == 0) return;
        GestureBinding.instance.pointerSignalResolver.register(
          event,
          (_) => controller.nextPage(
            duration: const Duration(milliseconds: 1),
            curve: Curves.linear,
          ),
        );
      },
      child: child,
    );
  }

  /// 搭一个和推荐页同构的竖向轮播。[listenerInside] 决定滚轮监听挂在哪一层。
  Future<CarouselSliderController> pumpCarousel(
    WidgetTester tester, {
    required bool listenerInside,
    required List<int> pageChanges,
  }) async {
    final controller = CarouselSliderController();

    final carousel = CarouselSlider.builder(
      carouselController: controller,
      itemCount: 3,
      options: CarouselOptions(
        height: viewportHeight,
        viewportFraction: 1.0,
        enableInfiniteScroll: false,
        scrollDirection: Axis.vertical,
        onPageChanged: (index, reason) => pageChanges.add(index),
      ),
      itemBuilder: (context, index, realIndex) {
        // 和推荐页一样撑满整页：item 内容不填满的话命中测试根本落不到它身上
        final item = SizedBox.expand(
          child: ColoredBox(color: Colors.primaries[index]),
        );
        return listenerInside
            ? wheelListener(child: item, controller: controller)
            : item;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: viewportHeight,
            child: listenerInside
                ? carousel
                : wheelListener(child: carousel, controller: controller),
          ),
        ),
      ),
    );

    return controller;
  }

  /// 在轮播中间滚一格滚轮
  Future<void> wheel(WidgetTester tester, double dy) async {
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    pointer.hover(tester.getCenter(find.byType(CarouselSlider)));
    await tester.sendEventToBinding(pointer.scroll(Offset(0, dy)));
    await tester.pumpAndSettle();
  }

  testWidgets('监听挂在 item 内部时，滚轮能翻到下一页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: true, pageChanges: pageChanges);

    await wheel(tester, 120);

    expect(pageChanges, [1], reason: '向下滚应该翻到第 2 页');
  });

  testWidgets('监听挂在外层时抢不过 Scrollable，滚轮翻不动页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: false, pageChanges: pageChanges);

    await wheel(tester, 120);

    expect(pageChanges, isEmpty, reason: '外层监听被 Scrollable 抢走，页面不动');
  });
}
