import 'package:admin/api/user_message.dart';
import 'package:admin/model/user_message.dart';
import 'package:admin/pages/message/message_view.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessageState();
}

class _MessageState extends State<MessagePage> {
  late Future<List<UserMessage>> _userMessageList;

  @override
  void initState() {
    super.initState();
    _userMessageList = getUserMessage();
  }

  @override
  void dispose() {
    print('dispose');
    super.dispose();
  }

  void _reload() => setState(() {
    _userMessageList = getUserMessage();
  });
  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5.0),
            color: theme.colorScheme.secondary,
          ),
          child: FutureBuilder(
            future: _userMessageList,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return FeedPlaceholder(text: '列表加载失败', onRetry: _reload);
              }
              final userList = snapshot.data!;
              if (userList.isEmpty) {
                return FeedPlaceholder(text: '暂无数据', onRetry: _reload);
              }
              return MessageView(userList: userList);
            },
          ),
        ),
      ),
    );
  }
}
