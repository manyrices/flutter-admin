import 'package:admin/config/store.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_input.dart';
import 'package:admin/pages/chat/chat_message.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageScaffold extends StatefulWidget {
  const MessageScaffold({super.key, required this.user});
  final UserInfo user;

  @override
  State<MessageScaffold> createState() => _MessageScaffoldState();
}

class _MessageScaffoldState extends State<MessageScaffold> {
  @override
  Widget build(BuildContext context) {
    final colorTheme = ShadTheme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ShadAvatar(widget.user.avatarThumb?.urlList[0]),
            SizedBox(width: 20),
            Text(widget.user.nickname ?? '', style: TextStyle(fontSize: 16)),
          ],
        ),
        actions: [
          MediaQuery.sizeOf(context).width >=
                  ShadTheme.of(context).breakpoints.lg.value
              ? ShadIconButton.ghost(
                  icon: Icon(LucideIcons.x),
                  onPressed: () {
                    layoutExpanded.value = false;
                  },
                )
              : SizedBox(),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(color: colorTheme.secondary),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: ChatMessageList(),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: colorTheme.secondary),
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
        child: MessageInput(),
      ),
    );
  }
}
