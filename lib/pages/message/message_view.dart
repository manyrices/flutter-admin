import 'package:admin/config/store.dart';
import 'package:admin/model/user_message.dart';
import 'package:admin/pages/message/message_content.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageView extends StatefulWidget {
  const MessageView({super.key, required this.userList});

  final List<UserMessage> userList;
  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    final keyword = _query.trim().toLowerCase();
    final filtered = keyword.isEmpty
        ? widget.userList
        : widget.userList
              .where(
                (item) => (item.nickname ?? '').toLowerCase().contains(keyword),
              )
              .toList();
    // 嵌套 Navigator：列表项的跳转只发生在 MessageView 内部，
    // 不会 push 到 MainApp 的根导航器上。
    // 用 pages 而不是 onGenerateRoute：列表页直接作为页面 child，
    // 外层 setState / 主题切换时能跟着重建；
    // onGenerateRoute 里的 builder 闭包只在首次创建路由时执行一次，
    // 会一直用旧的主题色和旧的过滤结果。
    return Navigator(
      pages: [
        MaterialPage(
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: colorTheme.secondary,
              title: Text('消息', style: TextStyle(color: colorTheme.primary)),
              actions: [
                MediaQuery.sizeOf(context).width >=
                        ShadTheme.of(context).breakpoints.sm.value
                    ? ShadIconButton.ghost(
                        icon: Icon(LucideIcons.x),
                        onPressed: () => layoutExpanded.value = false,
                      )
                    : SizedBox(),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: ShadInput(
                    placeholder: const Text('搜索'),
                    leading: Icon(LucideIcons.search, size: 16),
                    decoration: ShadDecoration(color: colorTheme.background),
                    onChanged: (value) => setState(() {
                      _query = value;
                    }),
                  ),
                ),
              ),
            ),
            body: filtered.isEmpty
                ? Center(
                    child: Text(
                      '没有找到相关信息',
                      style: TextStyle(color: colorTheme.mutedForeground),
                    ),
                  )
                : messageViewItem(context, filtered),
          ),
        ),
      ],
      onDidRemovePage: (page) {},
    );
  }
}

/// 左右滑动的页面切换路由：新页面从右侧滑入，返回时向右侧滑出。
Route<T> slideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

Widget messageViewItem(BuildContext context, List<UserMessage> userList) {
  final theme = ShadTheme.of(context);
  return ListView.separated(
    itemCount: userList.length,
    itemBuilder: (context, index) {
      UserMessage item = userList[index];
      return LimitedBox(
        maxHeight: 100,
        child: ListTile(
          onTap: () {
            Navigator.push(context, slideRoute(MessageViewContent(user: item)));
          },
          contentPadding: EdgeInsets.all(5.0),
          leading: ShadAvatar(item.avatarThumb?.urlList[0], size: Size(60, 60)),
          title: Text(item.nickname!),
          subtitle: Text(
            '对方回复或关注你之前，只能发送一条文字消息，请礼貌发言，自觉遵守平台规范',
            style: TextStyle(color: theme.colorScheme.mutedForeground),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    },
    separatorBuilder: (context, index) => Divider(
      height: 5,
      thickness: .5,
      indent: 70,
      endIndent: 20,
      color: theme.colorScheme.mutedForeground,
    ),
  );
}
