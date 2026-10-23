import 'package:admin/config/store.dart';
import 'package:admin/model/user_message.dart';
import 'package:admin/pages/message/message_input.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageViewContent extends StatefulWidget {
  const MessageViewContent({super.key, required this.user});
  final UserMessage user;

  @override
  State<MessageViewContent> createState() => _MessageViewContentState();
}

class _MessageViewContentState extends State<MessageViewContent> {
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
                  ShadTheme.of(context).breakpoints.sm.value
              ? ShadIconButton.ghost(
                  icon: Icon(LucideIcons.x),
                  onPressed: () {
                    layoutExpanded.value = false;
                  },
                )
              : SizedBox(),
        ],
      ),
      body: Expanded(
        child: Container(
          decoration: BoxDecoration(color: colorTheme.secondary),
          child: Center(child: Text('hello')),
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
