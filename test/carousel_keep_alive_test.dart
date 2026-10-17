import 'package:admin/widget/keep_alive.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// carousel_slider 内部是 PageView.builder，cacheExtent 恒为 0（它没暴露
/// allowImplicitScrolling），所以 item 一滚出视口就会被 dispose。
/// KeepAliveItem 靠 AutomaticKeepAliveClientMixin 把它留住——这些用例把这件事钉住。
void main() {
  const viewportHeight = 600.0;

  Future<void> pumpCarousel(
    WidgetTester tester, {
    required bool keepAlive,
    required Map<int, int> initCounts,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: viewportHeight,
            child: CarouselSlider.builder(
              itemCount: 3,
              options: CarouselOptions(
                height: viewportHeight,
                viewportFraction: 1.0,
                enableInfiniteScroll: false,
                scrollDirection: Axis.horizontal,
              ),
              itemBuilder: (context, index, realIndex) {
                final item = _InitCounter(index: index, initCounts: initCounts);
                return SizedBox.expand(
                  child: keepAlive ? KeepAliveItem(child: item) : item,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> swipe(WidgetTester tester, Offset offset) async {
    await tester.drag(find.byType(CarouselSlider), offset);
    await tester.pumpAndSettle();
  }

  testWidgets('KeepAliveItem 让 item 滚出视口后不被销毁', (tester) async {
    final initCounts = <int, int>{};
    await pumpCarousel(tester, keepAlive: true, initCounts: initCounts);
    expect(initCounts[0], 1, reason: '首屏只构建第 1 页');

    await swipe(tester, const Offset(-600, 0)); // 翻到第 2 页，第 1 页滚出视口
    await swipe(tester, const Offset(600, 0)); // 再翻回来

    expect(initCounts[0], 1, reason: '第 1 页一直活着，initState 只跑一次');
  });

  testWidgets('反证：不包 KeepAliveItem 时 item 会被销毁重建', (tester) async {
    final initCounts = <int, int>{};
    await pumpCarousel(tester, keepAlive: false, initCounts: initCounts);
    expect(initCounts[0], 1, reason: '首屏只构建第 1 页');

    await swipe(tester, const Offset(-600, 0));
    await swipe(tester, const Offset(600, 0));

    expect(initCounts[0], 2, reason: '滚出视口就被 dispose，翻回来重新 initState');
  });

  testWidgets('alive 置 false 后 item 不再保活', (tester) async {
    final initCounts = <int, int>{};
    final alive = ValueNotifier<bool>(true);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: viewportHeight,
            child: ValueListenableBuilder<bool>(
              valueListenable: alive,
              builder: (context, value, _) => CarouselSlider.builder(
                itemCount: 3,
                options: CarouselOptions(
                  height: viewportHeight,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: false,
                  scrollDirection: Axis.horizontal,
                ),
                itemBuilder: (context, index, realIndex) => SizedBox.expand(
                  child: KeepAliveItem(
                    alive: value,
                    child: _InitCounter(index: index, initCounts: initCounts),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    alive.value = false; // 关掉保活
    await tester.pump();

    await swipe(tester, const Offset(-600, 0));
    await swipe(tester, const Offset(600, 0));

    expect(initCounts[0], 2, reason: '取消保活后会被正常回收');
  });
}

class _InitCounter extends StatefulWidget {
  const _InitCounter({required this.index, required this.initCounts});

  final int index;
  final Map<int, int> initCounts;

  @override
  State<_InitCounter> createState() => _InitCounterState();
}

class _InitCounterState extends State<_InitCounter> {
  @override
  void initState() {
    super.initState();
    widget.initCounts[widget.index] = (widget.initCounts[widget.index] ?? 0) + 1;
  }

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: Colors.primaries[widget.index]);
}
