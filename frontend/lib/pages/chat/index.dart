import 'package:admin/api/chat.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_view.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late Future<List<UserInfo>> _userInfoList;
  @override
  void initState() {
    super.initState();
    _userInfoList = getUserInfoList();
  }

  // 注意：这里必须用块体。箭头写法 `setState(() => _userInfoList = getUserInfoList())`
  // 会把赋值表达式的值（一个 Future）返回给 setState；debug 模式下 setState 检测到
  // 回调返回 Future 会直接抛错，导致 markNeedsBuild 不执行——请求照发，界面不刷新，
  // 只有等别的重建（比如窗口尺寸变化）发生时才显示出来。release 模式没有断言，所以看不出来。
  void _reload() {
    setState(() {
      _userInfoList = getUserInfoList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        // 半透明表面，让背景的主题光晕能隐约透出来
        color: colorScheme.secondary.withValues(alpha: 0.55),
        border: Border.all(color: colorScheme.border.withValues(alpha: 0.7)),
      ),
      child: FutureBuilder<List<UserInfo>>(
        future: _userInfoList,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return FeedPlaceholder(key: const ValueKey('error'), text: '列表加载失败', onRetry: _reload);
          }
          if (snapshot.hasError) {
            return FeedPlaceholder(key: const ValueKey('empty'), text: '列表加载失败', onRetry: _reload);
          }
          final userList = snapshot.requireData;
          if (userList.isEmpty) {
            return FeedPlaceholder(key: const ValueKey('empty1'),text: '暂无数据', onRetry: _reload);
          }
          return ChatView(userList: userList, key: const ValueKey('chat'),);
        },
      ),
    );
  }
}
