import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_close_button.dart';
import 'package:admin/pages/chat/chat_input.dart';
import 'package:admin/pages/chat/chat_message.dart';
import 'package:admin/widget/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class MessageScaffold extends StatelessWidget {
  const MessageScaffold({super.key, required this.user});

  final UserInfo user;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(avatar: user.avatarThumb),
            const SizedBox(width: 20),
            Text(user.nickname ?? '', style: const TextStyle(fontSize: 16)),
          ],
        ),
        actions: const [ChatCloseButton()],
      ),
      body: Container(
        color: colorScheme.secondary,
        padding: const EdgeInsets.all(10),
        child: const ChatMessageList(),
      ),
      bottomNavigationBar: Container(
        color: colorScheme.secondary,
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 20),
        child: const MessageInput(),
      ),
    );
  }
}
