import 'dart:async';
import 'dart:math' as math;

import 'package:admin/pages/follow/user_data.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

// const bgImgUrl = 'https://i0.hdslb.com/bfs/space/cb1c3ef50e22b6096fde67febe863494caefebad.png@732w_170h_1c.webp';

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
    return Container(child: _LargerrList(userData: userData));
  }
}

class _LargerrList extends StatelessWidget {
  const _LargerrList({required this.userData});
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
                  print(item.nickname);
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
                      final avatarSize = constraints.maxHeight.isFinite
                          ? math.min(80.0, constraints.maxHeight)
                          : 80.0;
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
                          Expanded(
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
                                _FollowButton(),
                              ],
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

class _FollowButton extends StatefulWidget {
  @override
  State<_FollowButton> createState() {
    return _FollowButtonState();
  }
}

class _FollowButtonState extends State<_FollowButton> {
  bool _status = true;
  bool _loading = false;
  Timer? _timer;
  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    final icon = _loading
        ? Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator.adaptive(),
            ),
          )
        : Icon(
            _status ? LucideIcons.menu : LucideIcons.plus,
            color: _status ? colorTheme.primary : colorTheme.primaryForeground,
          );
    return ShadButton.outline(
      hoverBackgroundColor: _status
          ? colorTheme.primaryForeground
          : Colors.blueAccent,
      backgroundColor: _status
          ? colorTheme.primaryForeground
          : Colors.blueAccent,
      enabled: !_loading,
      leading: icon,
      child: Text(
        _status ? '已关注' : '关注',
        style: TextStyle(
          color: _status ? colorTheme.primary : colorTheme.primaryForeground,
        ),
      ),
      onPressed: () {
        _timer?.cancel();
        setState(() {
          _loading = true;
        });
        _timer = Timer(const Duration(seconds: 2), () {
          setState(() {
            _loading = false;
            _status = !_status;
          });
        });
      },
    );
  }
}
