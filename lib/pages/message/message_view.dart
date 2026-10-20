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
    return Scaffold(
      backgroundColor: colorTheme.secondary,
      appBar: AppBar(
        backgroundColor: colorTheme.secondary,
        title: Text('消息', style: TextStyle(color: colorTheme.primary)),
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
    );
  }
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MessageViewContent(user: item),
              ),
            );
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
