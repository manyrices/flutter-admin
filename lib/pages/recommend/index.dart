import 'dart:async';

import 'package:admin/config/fetch.dart';
import 'package:admin/widget/adaptive_player.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 推荐页：竖向翻页的视频流。
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  /// 在 initState 里取一次并存下来。
  /// 不能写成 `FutureBuilder(future: _loadVideos())`——build 会被反复调用，
  /// 每次重建都会重新发一次请求。
  late Future<List<String>> _videos;

  @override
  void initState() {
    super.initState();
    _videos = _loadVideos();
  }

  /// GET /video/all。失败时 [Fetch] 会 rethrow，由 FutureBuilder 的 error 分支兜住。
  Future<List<String>> _loadVideos() async {
    // 这里不能写 Fetch.get<List<String>>：后端返回的是 JSON 数组，Dio 解出来是
    // List<dynamic>，_unwrap 里的 `body as T?` 会抛 CastError。
    // 假数据的字面量恰好是 List<String>，所以只有连真接口时才会炸。
    final list = await Fetch.get<List<dynamic>>('/video/all');
    return list?.whereType<String>().toList() ?? const <String>[];
  }

  void _reload() => setState(() => _videos = _loadVideos());

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.0),
      child: ColoredBox(
        color: Colors.black,
        child: FutureBuilder<List<String>>(
          future: _videos,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _FeedPlaceholder(text: '视频加载失败', onRetry: _reload);
            }
            final urls = snapshot.data!;
            if (urls.isEmpty) {
              return _FeedPlaceholder(text: '暂无视频', onRetry: _reload);
            }
            return _VideoFeed(urls: urls);
          },
        ),
      ),
    );
  }
}

/// 竖向整页翻动的视频流
class _VideoFeed extends StatefulWidget {
  const _VideoFeed({required this.urls});

  final List<String> urls;

  @override
  State<_VideoFeed> createState() => _VideoFeedState();
}

class _VideoFeedState extends State<_VideoFeed> {
  /// 滚轮翻页的冷却时间。
  ///
  /// 翻页是瞬时的、没有动画可以依托，只能用时间窗口节流：触摸板一次滑动连发
  /// 几十格 PointerScrollEvent，不拦会一下飞过好几条视频。
  static const _wheelCooldown = Duration(milliseconds: 200);

  /// 当前页下标，只有它播放。
  ///
  /// 用 ValueNotifier 而不是 setState：carousel_slider 的 didUpdateWidget 每次都会
  /// 新建内部的 PageController，重建轮播本身有把当前页甩回初始页的风险
  /// （home.dart 里那句"避免每次翻页都重建 CarouselSlider 的 PageController"就是这个坑）。
  /// 这里只让每个 item 自己监听，轮播子树不重建。
  final _current = ValueNotifier<int>(0);

  final _carousel = CarouselSliderController();

  Timer? _wheelCooldownTimer;
  bool _wheelLocked = false;

  @override
  void dispose() {
    _wheelCooldownTimer?.cancel();
    _current.dispose();
    super.dispose();
  }

  /// 滚轮翻页：向下滚（dy > 0）下一页，向上滚上一页。
  ///
  /// Listener 必须放在 item 内部——也就是 PageView 的 Scrollable 之下。Scrollable
  /// 自己也会处理滚轮（scrollable.dart 的 _receivedPointerSignal），而
  /// PointerSignalResolver 是"最内层先注册者胜出"，挂在外层抢不过它。
  ///
  /// 翻页用 jumpToPage 而不是 nextPage/previousPage，这点是必须的：后者走
  /// animateTo，会创建 DrivenScrollActivity，而它的 shouldIgnorePointer 为 true——
  /// 动画期间 Scrollable 会把整个 item 子树包进 IgnorePointer，这个 Listener 收不到
  /// 任何事件，紧随其后的几格滚轮就落到 Scrollable 手里：goIdle 取消动画、
  /// forcePixels 一小段、再 goBallistic 用 page.round() 吸回最近的整页。
  /// 动画还没过半，round 回的就是原页——表现正是"滚到一半又弹回当前页"。
  /// jumpToPage 不产生动画，没有这个窗口，Listener 全程存活。
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      // 冷却期内也要把事件吃掉（只丢弃、不翻页），不能放生给 Scrollable
      if (_wheelLocked) return;
      _wheelLocked = true;
      _wheelCooldownTimer?.cancel();
      _wheelCooldownTimer = Timer(_wheelCooldown, () => _wheelLocked = false);
      _jumpBy(delta > 0 ? 1 : -1);
    });
  }

  void _jumpBy(int step) {
    if (!mounted || !_carousel.ready) return;
    // jumpToPage 收的是绝对的真实下标，越界会自动绕回
    _carousel.jumpToPage(_current.value + step);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 高度取父容器给的实际约束。MediaQuery.sizeOf(context).height 是整个窗口
        // 高度，而这里只是导航栏、页脚之外剩下的那块空间；一旦父级不再强制高度
        // （例如把本页放进 Column），按窗口高度算就会溢出。
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height;

        return CarouselSlider.builder(
          carouselController: _carousel,
          // 本页是嵌在 home.dart 那个横向轮播里的，必须关掉这层自带的手势包装。
          // carousel_slider 会给每个轮播挂一个 PanGestureRecognizer
          // （_MultipleGestureRecognizer，只用于暂停自动播放、不负责滚动）。
          // 鼠标输入的 pan slop 只有 1px，内外两个识别器会在同一帧"接受"，
          // 而手势竞技场按命中路径派发、内层先到先赢——于是横向拖拽被内层这个
          // 什么都不做的 pan 吞掉，外层轮播既收不到 pan 也收不到自己 Scrollable
          // 的横向 drag，表现就是首页左右滑动失灵。
          // 关掉后内层仍由自己的 Scrollable 处理竖向拖拽，不受影响。
          disableGesture: true,
          itemCount: widget.urls.length,
          options: CarouselOptions(
            height: height,
            viewportFraction: 1.0, // 每页占满整个视口
            enableInfiniteScroll: true,
            scrollDirection: Axis.vertical,
            // 越过半页就切播放权：旧页立即暂停，不会和新页叠着出声
            onPageChanged: (index, reason) => _current.value = index,
          ),
          itemBuilder: (context, index, realIndex) => Listener(
            // opaque 让整个 item 都参与命中测试，滚轮落在画面任意位置都算数
            behavior: HitTestBehavior.opaque,
            onPointerSignal: _onPointerSignal,
            // 显式撑满整页，把滚轮的命中区域和播放器实际渲染尺寸解耦：
            // 否则播放器一旦没填满（加载失败、比例兜底），空白处滚轮就没反应
            child: SizedBox.expand(
              child: ValueListenableBuilder<int>(
                valueListenable: _current,
                builder: (context, current, _) => AdaptivePlayer(
                  // 带上 key：翻页时保证控制器跟着 URL 走，而不是被复用给下一个视频
                  key: ValueKey(widget.urls[index]),
                  url: widget.urls[index],
                  playing: index == current,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 加载失败 / 空列表时的占位
class _FeedPlaceholder extends StatelessWidget {
  const _FeedPlaceholder({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          ShadButton.secondary(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}
