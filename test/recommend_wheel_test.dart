import 'dart:async';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 推荐页的滚轮翻页有两个不显眼的前提，这个文件把它们钉住：
///
/// 1. [Listener] 必须挂在 item 内部（PageView 的 Scrollable 之下）。Scrollable 自己
///    也会处理滚轮，而 PointerSignalResolver 是"最内层先注册者胜出"，挂在外层抢不过它。
///
/// 2. 翻页必须用 [CarouselSliderController.jumpToPage] 这种不带动画的方式。改用
///    nextPage（内部是 animateTo）的话，DrivenScrollActivity 的 shouldIgnorePointer
///    为 true，Scrollable 会在动画期间把整个 item 子树包进 IgnorePointer——这个
///    Listener 就收不到事件了，紧随其后的滚轮落到 Scrollable 手里被吸回最近的整页，
///    表现就是"滚到一半又弹回当前页"。
void main() {
  const viewportHeight = 600.0;

  /// 复刻 _VideoFeedState 的滚轮处理：jumpToPage + 时间冷却
  final pagers = <_WheelPager>[];

  tearDown(() {
    for (final pager in pagers) {
      pager.dispose();
    }
    pagers.clear();
  });

  /// 搭一个和推荐页同构的竖向轮播。[listenerInside] 决定滚轮监听挂在哪一层。
  Future<CarouselSliderController> pumpCarousel(
    WidgetTester tester, {
    required bool listenerInside,
    required List<int> pageChanges,
  }) async {
    final controller = CarouselSliderController();
    final pager = _WheelPager(controller);
    pagers.add(pager);

    final carousel = CarouselSlider.builder(
      carouselController: controller,
      itemCount: 3,
      options: CarouselOptions(
        height: viewportHeight,
        viewportFraction: 1.0,
        enableInfiniteScroll: false,
        scrollDirection: Axis.vertical,
        onPageChanged: (index, reason) {
          pageChanges.add(index);
          pager.current = index;
        },
      ),
      itemBuilder: (context, index, realIndex) {
        // 和推荐页一样撑满整页：item 内容不填满的话命中测试根本落不到它身上
        final item = SizedBox.expand(
          child: ColoredBox(color: Colors.primaries[index]),
        );
        return listenerInside
            ? pager.wrap(item)
            : item;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: viewportHeight,
            child: listenerInside ? carousel : pager.wrap(carousel),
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
    await tester.pump();
  }

  /// 冷却用的 Timer 是真实存在的，跑完再结束用例，
  /// 否则 flutter_test 会以 "A Timer is still pending" 失败
  Future<void> drainCooldown(WidgetTester tester) =>
      tester.pump(const Duration(milliseconds: 250));

  testWidgets('监听挂在 item 内部时，滚轮翻到下一页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: true, pageChanges: pageChanges);

    await wheel(tester, 120);

    expect(pageChanges, [1], reason: '向下滚应该翻到第 2 页');
    await drainCooldown(tester);
  });

  testWidgets('冷却期内连发多格滚轮只翻一页，且不会弹回原页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: true, pageChanges: pageChanges);

    // 触摸板一次滑动会连发几十格，这里只模拟两格
    await wheel(tester, 120);
    await wheel(tester, 120);

    expect(pageChanges, [1], reason: '第二格被冷却吃掉，页面停在第 2 页而不是弹回或连翻');
    await drainCooldown(tester);
  });

  testWidgets('冷却期过后可以再翻一页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: true, pageChanges: pageChanges);

    await wheel(tester, 120);
    await tester.pump(const Duration(milliseconds: 300)); // 等冷却结束
    await wheel(tester, 120);

    expect(pageChanges, [1, 2], reason: '冷却结束后第二格应该正常翻页');
    await drainCooldown(tester);
  });

  testWidgets('监听挂在外层时抢不过 Scrollable，滚轮翻不动页', (tester) async {
    final pageChanges = <int>[];
    await pumpCarousel(tester, listenerInside: false, pageChanges: pageChanges);

    await wheel(tester, 120);

    expect(pageChanges, isEmpty, reason: '外层监听被 Scrollable 抢走，页面不动');
  });
}

/// 复刻 _VideoFeedState._onPointerSignal：把滚轮转成 jumpToPage，带时间冷却
class _WheelPager {
  _WheelPager(this._controller);

  static const _cooldown = Duration(milliseconds: 200);

  final CarouselSliderController _controller;
  Timer? _cooldownTimer;
  bool _locked = false;

  /// 当前页真实下标，由 onPageChanged 同步
  int current = 0;

  Widget wrap(Widget child) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerSignal: _onPointerSignal,
    child: child,
  );

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      // 冷却期内也要把事件吃掉，不能放生给 Scrollable
      if (_locked) return;
      _locked = true;
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer(_cooldown, () => _locked = false);
      _controller.jumpToPage(current + (delta > 0 ? 1 : -1));
    });
  }

  void dispose() => _cooldownTimer?.cancel();
}
