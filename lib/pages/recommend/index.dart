import 'package:admin/config/fetch.dart';
import 'package:admin/widget/adaptive_player.dart';
import 'package:carousel_slider/carousel_slider.dart';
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
  /// 当前页下标，只有它播放。
  ///
  /// 用 ValueNotifier 而不是 setState：carousel_slider 的 didUpdateWidget 每次都会
  /// 新建内部的 PageController，重建轮播本身有把当前页甩回初始页的风险
  /// （home.dart 里那句"避免每次翻页都重建 CarouselSlider 的 PageController"就是这个坑）。
  /// 这里只让每个 item 自己监听，轮播子树不重建。
  final _current = ValueNotifier<int>(0);

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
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
          itemCount: widget.urls.length,
          options: CarouselOptions(
            height: height,
            viewportFraction: 1.0, // 每页占满整个视口
            enableInfiniteScroll: true,
            scrollDirection: Axis.vertical,
            // 越过半页就切播放权：旧页立即暂停，不会和新页叠着出声
            onPageChanged: (index, reason) => _current.value = index,
          ),
          itemBuilder: (context, index, realIndex) => ValueListenableBuilder<int>(
            valueListenable: _current,
            builder: (context, current, _) => AdaptivePlayer(
              // 带上 key：翻页时保证控制器跟着 URL 走，而不是被复用给下一个视频
              key: ValueKey(widget.urls[index]),
              url: widget.urls[index],
              playing: index == current,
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
