import 'package:admin/api/user_message.dart';
import 'package:admin/model/user_message.dart';
import 'package:flutter/widgets.dart';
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
  Widget build(BuildContext context) {
    return Text('123321');
  }
}

Widget UserList(BuildContext context) {
  return ListView(
    children: [
      
    ],
  );
}

Widget UserItem(BuildContext context, String avatarUrl) {
  return Row(
    children: [
      ShadAvatar(avatarUrl),
      Column(
        children: [

        ],
      )
    ],
  );
}