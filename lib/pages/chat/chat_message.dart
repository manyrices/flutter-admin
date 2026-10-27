import 'package:admin/api/chat.dart';
import 'package:admin/model/chat.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ChatMessageList extends StatefulWidget {
  const ChatMessageList({super.key});
  @override
  State<StatefulWidget> createState() {
    return _ChatMessageState();
  }
}

class _ChatMessageState extends State<ChatMessageList> {
  late Future<ChatSession> _chatMessage;

  @override
  void initState() {
    super.initState();
    _chatMessage = getChatSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _chatMessage,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('加载列表失败'));
        }
        final session = snapshot.data;
        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ListView.separated(
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemCount: session?.messages.length ?? 0,
            itemBuilder: (context, index) {
              final item = session?.messages[index];
              return switch (item) {
                ImageMessage(:final payload, :final senderId) => LimitedBox(
                  maxHeight: 200,
                  child: Row(
                    crossAxisAlignment: .start,
                    mainAxisAlignment: reAlign(senderId),
                    children: reSort([
                      ShadAvatar(
                        session?.conversation.participantById(senderId)?.avatar,
                      ),
                      SizedBox(width: 10),
                      ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(10),
                        child: Image(image: NetworkImage(payload.url)),
                      ),
                    ], senderId),
                  ),
                ),
                DateHeaderMessage(:final payload) => Center(
                  child: Text(payload.label),
                ),
                TextMessage(:final payload, :final senderId) => Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: reAlign(senderId),
                  crossAxisAlignment: .start,
                  children: reSort([
                    ShadAvatar(
                      session?.conversation.participantById(senderId)?.avatar,
                    ),
                    Flexible(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: ShadTheme.of(context).colorScheme.background,
                        ),
                        child: Text(payload.text),
                      ),
                    ),
                  ], senderId),
                ),
                _ => const SizedBox.shrink(),
              };
            },
          ),
        );
      },
    );
  }
}

MainAxisAlignment reAlign(String senderId) {
  if (senderId == 'user_me') {
    return MainAxisAlignment.end;
  } else {
    return MainAxisAlignment.start;
  }
}

List<Widget> reSort(List<Widget> widgetList, String senderId) {
  if (senderId == 'user_me') {
    return widgetList.reversed.toList();
  } else {
    return widgetList;
  }
}
