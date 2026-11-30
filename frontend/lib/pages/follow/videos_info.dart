import 'package:admin/api/video.dart';
import 'package:admin/model/global.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/model/video.dart';
import 'package:admin/pages/follow/button.dart';
import 'package:admin/utils/utils.dart';
import 'package:admin/widget/expandable_text.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

class VideosSheet extends StatelessWidget {
  const VideosSheet({super.key, required this.user});
  final UserInfo user;

  @override
  Widget build(BuildContext context) {
    return ShadSheet(
      padding: EdgeInsets.all(0),
      scrollable: false,
      constraints: BoxConstraints(maxWidth: 512),
      child: VideoScaffold(user: user),
    );
  }
}

class VideoScaffold extends StatelessWidget {
  const VideoScaffold({super.key, required this.user});
  final UserInfo user;

  Widget columnWidget(String value, String desc, {bool divider = false}) {
    return Builder(
      builder: (context) {
        final colorTheme = ShadTheme.of(context).colorScheme;
        return Center(
          child: Column(
            mainAxisAlignment: .center,
            mainAxisSize: .min,
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              Text(
                desc,
                style: TextStyle(color: colorTheme.mutedForeground),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: colorTheme.background,
            pinned: true,
            expandedHeight: 200,
            flexibleSpace: Builder(
              builder: (context) {
                // SliverAppBar 会把当前折叠高度通过 FlexibleSpaceBarSettings 传下来，
                // 依靠它就能够在滚动过程中（而不是只在滚动结束时）更新标题透明度。
                final settings = context
                    .dependOnInheritedWidgetOfExactType<
                      FlexibleSpaceBarSettings
                    >();
                final maxExtent = settings?.maxExtent ?? 200.0;
                final minExtent = settings?.minExtent ?? kToolbarHeight;
                final currentExtent = settings?.currentExtent ?? maxExtent;
                // 0 = 完全展开，1 = 吸顶
                final collapse = maxExtent <= minExtent
                    ? 1.0
                    : ((maxExtent - currentExtent) / (maxExtent - minExtent))
                          .clamp(0.0, 1.0);
                // 只在最后 20% 的折叠过程中淡入，即接近吸顶时才出现
                final titleOpacity = ((collapse - 0.8) / 0.2).clamp(0.0, 1.0);
                return FlexibleSpaceBar(
                  background: Image.network(
                    'https://picsum.photos/1200/630',
                    fit: BoxFit.cover,
                  ),
                  centerTitle: true,
                  title: Opacity(
                    opacity: titleOpacity,
                    child: Text(
                      user.nickname ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: colorTheme.background,
              ),
              padding: const EdgeInsets.all(8.0),
              child: LayoutGrid(
                areas: '''
                avatar followerCount followingCount totalFavorited
                avatar followButton followButton followButton
                nickname nickname nickname nickname
                extra extra extra extra
              ''',
                // auto 列让头像列只占 100 宽，剩下的宽度平均分给三个统计列
                columnSizes: [auto, 1.fr, 1.fr, 1.fr],
                // auto 行让每行贴合内容高度，不再被固定高度拉伸
                rowSizes: [auto, auto, auto, auto],
                rowGap: 8,
                children: [
                  ClipOval(
                    child: SizedBox.square(
                      dimension: 100,
                      child: user.avatarThumb?.urlList.isNotEmpty == true
                          ? Image.network(
                              user.avatarThumb!.urlList.first,
                              fit: BoxFit.cover,
                            )
                          : const ColoredBox(
                              color: Colors.transparent,
                              child: Icon(LucideIcons.userRound),
                            ),
                    ),
                  ).inGridArea('avatar'),
                  columnWidget(
                    user.followerCount.formatCount,
                    '粉丝',
                    divider: true,
                  ).inGridArea('followerCount'),
                  columnWidget(
                    user.followingCount.formatCount,
                    '关注',
                    divider: true,
                  ).inGridArea('followingCount'),
                  columnWidget(
                    user.totalFavorited.formatCount,
                    '获赞',
                  ).inGridArea('totalFavorited'),
                  Center(child: FollowButton()).inGridArea('followButton'),
                  Text(
                    user.nickname ?? '未知用户',
                    style: TextStyle(fontSize: 22),
                  ).inGridArea('nickname'),
                  ExpandableText(
                    user.signature == '' ? '用户很懒，没留下什么信息' : user.signature!,
                    maxLines: 4,
                  ).inGridArea('extra'),
                ],
              ),
            ),
          ),
          VideosInfo(),
        ],
      ),
    );
  }
}

class VideosInfo extends StatefulWidget {
  const VideosInfo({super.key});

  @override
  State<VideosInfo> createState() {
    return _VideosInfoState();
  }
}

class _VideosInfoState extends State<VideosInfo> {
  final _videoList = ValueNotifier<List<Video>>([]);
  final _query = PageList(pageIndex: 1, pageSize: 10);
  int totalPage = 0;

  void _fetchData() async {
    final value = await loadVideoPageList(_query);
    totalPage = value.totalPages ?? 0;
    _videoList.value = [..._videoList.value, ...value.list];
  }

  void _fetchNextData() async {
    if (_query.pageIndex >= totalPage) return;
    _query.pageIndex += 1;
    _fetchData();
  }

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Widget widgetForLoad() {
    return VisibilityDetector(
      key: Key('my-widget-key'),
      onVisibilityChanged: (_) {
        _fetchNextData();
      },
      child: SizedBox.square(dimension: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return DecoratedSliver(
      decoration: BoxDecoration(color: colorTheme.background),
      sliver: ValueListenableBuilder<List<Video>>(
        valueListenable: _videoList,
        builder: (context, value, child) {
          if (value.isEmpty) {
            // 空状态：CustomScrollView 的 slivers 只接受 sliver，
            // 所以用 SliverFillRemaining 承载普通的 box 组件。
            return SliverFillRemaining(
              hasScrollBody: false,
              child: FeedPlaceholder(text: '暂无内容', onRetry: _fetchData),
            );
          }
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
                childAspectRatio: 0.8,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index == value.length) {
                  return widgetForLoad();
                }
                final item = value[index];
                final colorScheme = ShadTheme.of(context).colorScheme;
                final likeCount = item.likeCount.formatCount;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      item.cover ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: colorScheme.muted,
                        child: Icon(
                          LucideIcons.imageOff,
                          color: colorScheme.mutedForeground,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(120),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.heart,
                              size: 12,
                              color: Colors.white,
                            ),
                            if (likeCount != '0') ...[
                              const SizedBox(width: 2),
                              Text(
                                likeCount,
                                style: const TextStyle(
                                  fontSize: 10,
                                  height: 1,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }, childCount: value.length + 1),
            ),
          );
        },
      ),
    );
  }
}