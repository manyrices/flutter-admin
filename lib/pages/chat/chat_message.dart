import 'package:flutter/widgets.dart';

class ChatMessage extends StatefulWidget {
  const ChatMessage({super.key});
  @override
  State<StatefulWidget> createState() {
    return _ChatMessageState();
  }
}

class _ChatMessageState extends State<ChatMessage> {
  @override
  Widget build(BuildContext context) {
    return Text('123321');  
  }
}