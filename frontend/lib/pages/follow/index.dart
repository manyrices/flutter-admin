import 'dart:math' as math;

import 'package:admin/pages/chat/chat_view.dart';
import 'package:admin/pages/follow/button.dart';
import 'package:admin/pages/follow/user_data.dart';
import 'package:admin/pages/follow/videos_info.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FollowPage extends StatefulWidget {
  const FollowPage({super.key});

  @override
  State<FollowPage> createState() {
    return _FollowPageState();
  }
}

class _FollowPageState extends State<FollowPage> {
  final userData = UserData();
  @override
  void initState() {
    super.initState();
    userData.fetchData();
  }

  @override
  void dispose() {
    userData.list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        title: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 350),
          child: ShadInput(
            placeholder: Text('输入关键词'),
            trailing: Icon(LucideIcons.search),
            onSubmitted: (value) {
              final text = value.trim();
              userData.fetchByName(text);
            },
          ),
        ),
      ),
      body: ShadResponsiveBuilder(
        builder: (context, breakpoint) {
          final isLarger = breakpoint >= ShadTheme.of(context).breakpoints.lg;
          if (isLarger) {
            return _FollowWebList(userData: userData);
          } else {
            return _FollowPhoneList(userData: userData);
          }
        },
      ),
    );
  }
}

class _FollowWebList extends StatelessWidget {
  const _FollowWebList({required this.userData});
  final UserData userData;

  Widget widgetForLoad() {
    return VisibilityDetector(
      key: Key('my-widget-key'),
      onVisibilityChanged: (_) {
        userData.fetchNexeData();
      },
      child: SizedBox.square(dimension: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: userData.list,
      builder: (context, value, child) {
        return GridView.builder(
          primary: false,
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 3.8,
          ),
          itemCount: value.length + 1,
          itemBuilder: (context, index) {
            if (value.isEmpty) {
              return FeedPlaceholder(
                key: const ValueKey('empty1'),
                text: '暂无数据',
                onRetry: userData.fetchData,
              );
            }
            if (index == value.length) {
              return widgetForLoad();
            }
            final item = value[index];
            final urls = item.avatarThumb?.urlList ?? const <String>[];
            final avatarUrl = urls.isEmpty ? '' : urls.first;
            final signature = item.signature?.trim() ?? '';
            return Card(
              elevation: 0,
              key: ValueKey(item.uid),
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                splashColor: Colors.blue.withAlpha(30),
                onTap: () {
                  showShadSheet(
                    context: context,
                    side: ShadSheetSide.right,
                    builder: ((context) => VideosSheet(user: item)),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final colorScheme = ShadTheme.of(context).colorScheme;
                      // 头像尺寸跟随行高，窄窗口下自动缩小，避免溢出
                      final signatureText = signature.isEmpty
                          ? '该用户很懒，没有签名'
                          : signature;
                      final avatarSize = math.min(
                        80.0,
                        math.min(
                          constraints.maxHeight.isFinite
                              ? constraints.maxHeight
                              : 80.0,
                          constraints.maxWidth * 0.45,
                        ),
                      );
                      // 右侧文本宽度；内容高于卡片时整体等比缩小，缩放页面也不会溢出
                      final textWidth = math.max(
                        0.0,
                        constraints.maxWidth - avatarSize - 12,
                      );
                      final avatarPlaceholder = ColoredBox(
                        color: colorScheme.muted,
                        child: Icon(
                          LucideIcons.userRound,
                          size: avatarSize / 2,
                          color: colorScheme.mutedForeground,
                        ),
                      );
                      return Row(
                        children: [
                          ClipOval(
                            child: SizedBox.square(
                              dimension: avatarSize,
                              child: avatarUrl.isEmpty
                                  ? avatarPlaceholder
                                  : Image.network(
                                      avatarUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          avatarPlaceholder,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: textWidth,
                            // **FittedBox 作用：对子组件进行等比例缩放 + 内部定位**，解决文本 / 内容溢出，常用于自适应文字
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: textWidth,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.nickname ?? '默认用户',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Tooltip(
                                      message: signatureText,
                                      child: ShadGestureDetector(
                                        child: Text(
                                          signatureText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: colorScheme.mutedForeground,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    FollowButton(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FollowPhoneList extends StatelessWidget {
  const _FollowPhoneList({required this.userData});
  final UserData userData;
  Widget widgetForLoad() {
    return VisibilityDetector(
      key: Key('my-widget-key'),
      onVisibilityChanged: (_) {
        userData.fetchNexeData();
      },
      child: SizedBox.square(dimension: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    return ValueListenableBuilder(
      valueListenable: userData.list,
      builder: (context, value, child) {
        return ListView.separated(
          itemCount: value.length + 1,
          separatorBuilder: (_, _) => Divider(
            height: 5,
            thickness: 0.5,
            indent: 70,
            endIndent: 20,
            color: colorScheme.mutedForeground,
          ),
          itemBuilder: (context, index) {
            if (value.isEmpty) {
              return FeedPlaceholder(
                key: const ValueKey('empty1'),
                text: '暂无数据',
                onRetry: userData.fetchData,
              );
            }
            if (index == value.length) {
              return widgetForLoad();
            }
            final item = value[index];
            final urls = item.avatarThumb?.urlList ?? const <String>[];
            final avatarUrl = urls.isEmpty ? '' : urls.first;
            final signature = item.signature?.trim() ?? '';
            return ListTile(
              onTap: () {
                Navigator.of(context).push(slideRoute(VideoScaffold(user: item)));
              },
              leading: ShadAvatar(avatarUrl),
              title: Text(
                item.nickname ?? '未知用户',
                style: TextStyle(fontSize: 20),
              ),
              subtitle: Text(
                signature,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colorScheme.mutedForeground),
              ),
              trailing: FollowButton(),
            );
          },
        );
      },
    );
  }
}
