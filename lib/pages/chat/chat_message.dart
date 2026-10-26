import 'package:admin/api/chat.dart';
import 'package:admin/model/chat.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ChatMessage extends StatefulWidget {
  const ChatMessage({super.key});
  @override
  State<StatefulWidget> createState() {
    return _ChatMessageState();
  }
}

class _ChatMessageState extends State<ChatMessage> {
  late Future<ChatSession> _chatMessage;

  @override
  void initState() {
    super.initState();
    _chatMessage = getChatSession();
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(future: _chatMessage, 
    builder:(context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(child: Text('加载列表失败'),);
      }
      final session = snapshot.data;
      return ListView.builder(
        itemCount: session?.messages.length,
        itemBuilder: (context, index) {
          final item = session?.messages[index];
          return switch (item?.type) {
            'date_header' => Center(child: Text(item.payload.text)),
            'text' => Row(
              mainAxisSize: .min,
              children: [
                ShadAvatar(session?.conversation.participantById(item!.id).avatar), 
                Container(
                  padding: EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadiusGeometry.circular(5.0),
                    color: ShadTheme.of(context).colorScheme.background
                  ),
                  child: Text(item?.payload.text),
                )
              ],),
              _ => SizedBox()
          };

        },
      );
    },);
  }
}