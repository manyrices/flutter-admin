import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 推荐页的视频流嵌在首页那个横向轮播里（home.dart 的 PageCarousel）。
///
/// carousel_slider 会给每个轮播挂一个 PanGestureRecognizer（_MultipleGestureRecognizer，
/// 只用于暂停自动播放，不负责滚动）。鼠标输入的 pan slop 只有 1px，内外两个识别器会在
/// 同一帧"接受"，而手势竞技场按命中路径派发、内层先到先赢——横向拖拽就被内层那个什么
/// 都不做的 pan 吞掉，外层既收不到 pan 也收不到自己 Scrollable 的横向 drag，
/// 表现就是首页左右滑动失灵。所以内层必须 disableGesture: true。
void main() {
  const viewportHeight = 600.0;

  Future<void> pumpNested(
    WidgetTester tester, {
    required bool innerDisableGesture,
    required List<int> outerPages,
    required List<int> innerPages,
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
                onPageChanged: (index, reason) => outerPages.add(index),
              ),
              itemBuilder: (context, index, realIndex) => CarouselSlider.builder(
                itemCount: 3,
                disableGesture: innerDisableGesture,
                options: CarouselOptions(
                  height: viewportHeight,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: false,
                  scrollDirection: Axis.vertical,
                  onPageChanged: (index, reason) => innerPages.add(index),
                ),
                itemBuilder: (context, i, r) => SizedBox.expand(
                  child: ColoredBox(color: Colors.primaries[i]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 用鼠标拖拽（鼠标的 slop 是 1px，正是出问题的场景）
  Future<void> drag(WidgetTester tester, Offset offset) async {
    await tester.drag(
      find.byType(CarouselSlider).first,
      offset,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('内层 disableGesture 后，外层横向滑动正常', (tester) async {
    final outerPages = <int>[];
    final innerPages = <int>[];
    await pumpNested(
      tester,
      innerDisableGesture: true,
      outerPages: outerPages,
      innerPages: innerPages,
    );

    await drag(tester, const Offset(-600, 0));

    expect(outerPages, [1], reason: '向左拖应该翻到外层的第 2 页');
  });

  testWidgets('反证：内层不禁用 gesture 时，外层横向滑动被吞掉', (tester) async {
    final outerPages = <int>[];
    final innerPages = <int>[];
    await pumpNested(
      tester,
      innerDisableGesture: false,
      outerPages: outerPages,
      innerPages: innerPages,
    );

    await drag(tester, const Offset(-600, 0));

    expect(outerPages, isEmpty, reason: '内层的 pan 吞掉横向拖拽，外层不动');
  });

  testWidgets('disableGesture 不影响内层自己的竖向滑动', (tester) async {
    final outerPages = <int>[];
    final innerPages = <int>[];
    await pumpNested(
      tester,
      innerDisableGesture: true,
      outerPages: outerPages,
      innerPages: innerPages,
    );

    await drag(tester, const Offset(0, -500));

    expect(innerPages, [1], reason: '向上拖应该翻内层的下一页');
    expect(outerPages, isEmpty, reason: '竖向拖拽不该带动外层');
  });
}
