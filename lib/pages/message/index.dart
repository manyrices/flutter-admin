import 'package:admin/api/user_message.dart';
import 'package:admin/model/user_message.dart';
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
  void _reload() => setState(() {
    _userMessageList = getUserMessage();
  });
  @override
  Widget build(BuildContext context) {
    return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.0),
          color: ShadTheme.of(context).colorScheme.secondary,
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
            return mssageListView(userList);
          },
        ),
      );
  }
}

Widget mssageListView(List<UserMessage> userList) {
  return ListView.builder(
    itemCount: userList.length,
    itemBuilder:(context, index) {
      UserMessage item = userList[index];
      return LimitedBox (
        maxHeight: 100,
        child: ListTile(
          leading: ShadAvatar(item.avatarThumb?.urlList[0]),
          title: Text(item.nickname!),
          subtitle: Text('对方回复或关注你之前，只能发送一条文字消息，请礼貌发言，自觉遵守', overflow: TextOverflow.ellipsis),
        ),
      );
    },
  );
}