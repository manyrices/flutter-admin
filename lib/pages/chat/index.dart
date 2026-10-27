import 'package:admin/api/chat.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_view.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  late Future<List<UserInfo>> _userInfoList;

  @override
  void initState() {
    super.initState();
    _userInfoList = getUserInfoList();
  }

  void _reload() {
    setState(() => _userInfoList = getUserInfoList());
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: colorScheme.secondary,
      ),
      child: FutureBuilder<List<UserInfo>>(
        future: _userInfoList,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // FutureBuilder 会把 Future 的错误吞进 snapshot，不主动打就看不到
            return FeedPlaceholder(text: '列表加载失败', onRetry: _reload);
          }
          final userList = snapshot.requireData;
          if (userList.isEmpty) {
            return FeedPlaceholder(text: '暂无数据', onRetry: _reload);
          }
          return ChatView(userList: userList);
        },
      ),
    );
  }
}
