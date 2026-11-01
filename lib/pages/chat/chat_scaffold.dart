import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_close_button.dart';
import 'package:admin/pages/chat/chat_data.dart';
import 'package:admin/pages/chat/chat_message.dart';
import 'package:admin/widget/message_input.dart';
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
            // Row 给非 flex 子项的是无限宽约束，Text 永远判定不了“溢出”。
            // 包一层 Flexible 才能拿到有限宽度，ellipsis 才会真正生效。
            Flexible(
              child: Text(
                user.nickname ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16),
              ),
            ),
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
        child: MessageInput(
          onSend: (text, clear) => ChatData.instance.sendMessage(text, clear),
          sendEnabled: ChatData.instance.isReady,
        ),
      ),
    );
  }
}
