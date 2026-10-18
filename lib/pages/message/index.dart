import 'package:flutter/widgets.dart';

class MessagePage extends StatefulWidget {
  const MessagePage({super.key});

  @override
  State<MessagePage> createState() => _MessageState();
}

class _MessageState extends State<MessagePage> {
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