import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_close_button.dart';
import 'package:admin/pages/chat/chat_scaffold.dart';
import 'package:admin/widget/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.userList});

  final List<UserInfo> userList;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  String _query = '';

  List<UserInfo> get _filteredUsers {
    final keyword = _query.trim().toLowerCase();
    if (keyword.isEmpty) return widget.userList;
    return widget.userList
        .where((user) => (user.nickname ?? '').toLowerCase().contains(keyword))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    // 嵌套 Navigator：列表项的跳转只发生在 ChatView 内部，不会 push 到根导航器。
    // 用 pages 而不是 onGenerateRoute：列表页作为页面 child，搜索过滤、主题切换
    // 等外层重建时能跟着更新；onGenerateRoute 的 builder 只在创建路由时执行一次。
    return Navigator(
      pages: [
        MaterialPage(
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: colorScheme.secondary,
              title: Text('消息', style: TextStyle(color: colorScheme.primary)),
              actions: const [ChatCloseButton()],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(52),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: ShadInput(
                    placeholder: const Text('搜索'),
                    leading: const Icon(LucideIcons.search, size: 16),
                    decoration: ShadDecoration(color: colorScheme.background),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
              ),
            ),
            body: _ChatUserList(userList: _filteredUsers),
          ),
        ),
      ],
      onDidRemovePage: (_) {},
    );
  }
}

class _ChatUserList extends StatelessWidget {
  const _ChatUserList({required this.userList});

  final List<UserInfo> userList;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    if (userList.isEmpty) {
      return Center(
        child: Text(
          '没有找到相关信息',
          style: TextStyle(color: colorScheme.mutedForeground),
        ),
      );
    }

    return ListView.separated(
      itemCount: userList.length,
      separatorBuilder: (_, _) => Divider(
        height: 5,
        thickness: 0.5,
        indent: 70,
        endIndent: 20,
        color: colorScheme.mutedForeground,
      ),
      itemBuilder: (context, index) => _ChatUserTile(user: userList[index]),
    );
  }
}

class _ChatUserTile extends StatelessWidget {
  const _ChatUserTile({required this.user});

  final UserInfo user;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.all(5),
      leading: UserAvatar(avatar: user.avatarThumb, size: const Size(60, 60)),
      title: Text(user.nickname ?? ''),
      subtitle: Text(
        '对方回复或关注你之前，只能发送一条文字消息，请礼貌发言，自觉遵守平台规范',
        style: TextStyle(color: colorScheme.mutedForeground),
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () {
        Navigator.of(context).push(slideRoute(MessageScaffold(user: user)));
      },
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
