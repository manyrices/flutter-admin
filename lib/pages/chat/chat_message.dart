import 'dart:async';

import 'package:admin/model/chat.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/pages/chat/chat_data.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:admin/widget/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 当前会话的消息列表。
class ChatMessageList extends StatefulWidget {
  const ChatMessageList({super.key});

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  late Future<ChatSession> _sessionFuture;
  final chatData = ChatData.instance;

  void _loadSession() {
    if (mounted) {
      _sessionFuture = chatData.loadSession();
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  @override
  void dispose() {
    chatData.disconnect();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _loadSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChatSession>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return FeedPlaceholder(text: '加载消息失败', onRetry: _reload);
        }
        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ValueListenableBuilder(
            valueListenable: chatData.messages,
            builder: (context, value, child) {
              return ListView.separated(
                reverse: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                itemCount: value.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final message = value[index];
                  return _MessageItem(
                    key: ValueKey(message.id),
                    session: snapshot.requireData,
                    message: message,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

/// 按消息类型分发到对应布局。sealed class 上穷举 switch，新增消息类型时会编译报错。
class _MessageItem extends StatelessWidget {
  const _MessageItem({super.key, required this.session, required this.message});

  final ChatSession session;
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return switch (message) {
      DateHeaderMessage(:final payload) => _CenteredLabel(text: payload.label),
      SystemMessage(:final payload) => _CenteredLabel(text: payload.text),
      TextMessage(:final payload, :final senderId) => _MessageRow(
        session: session,
        senderId: senderId,
        child: _TextBubble(text: payload.text),
      ),
      ImageMessage(:final payload, :final senderId) => _MessageRow(
        session: session,
        senderId: senderId,
        child: _ImageBubble(url: payload.url),
      ),
      EmojiMessage(:final payload, :final senderId) => _MessageRow(
        session: session,
        senderId: senderId,
        child: _EmojiBubble(code: payload.code),
      ),
    };
  }
}

/// 头像 + 气泡的一行；自己发的消息左右镜像。
class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.session,
    required this.senderId,
    required this.child,
  });

  final ChatSession session;
  final String senderId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isMine = senderId == session.currentUserId;
    final avatar = UserAvatar(avatar: _participantAvatar(session, senderId));
    final bubble = Flexible(child: child);
    const gap = SizedBox(width: 10);

    return Row(
      mainAxisAlignment: isMine
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: isMine ? [bubble, gap, avatar] : [avatar, gap, bubble],
    );
  }
}

/// 参与者只有头像 URL，转成 [Avatar] 交给 [UserAvatar] 统一兜底。
Avatar? _participantAvatar(ChatSession session, String senderId) {
  final url = session.conversation.participantById(senderId)?.avatar;
  return url == null ? null : Avatar(uri: null, urlList: [url]);
}

class _TextBubble extends StatelessWidget {
  const _TextBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ShadTheme.of(context).colorScheme.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text),
    );
  }
}

class _ImageBubble extends StatelessWidget {
  const _ImageBubble({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    Widget placeholder(IconData icon) => Container(
      width: 120,
      height: 120,
      color: colorScheme.muted,
      alignment: Alignment.center,
      child: Icon(icon, color: colorScheme.mutedForeground),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260, maxHeight: 200),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : placeholder(LucideIcons.image),
          errorBuilder: (context, error, stackTrace) =>
              placeholder(LucideIcons.imageOff),
        ),
      ),
    );
  }
}

class _EmojiBubble extends StatelessWidget {
  const _EmojiBubble({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Text(code, style: const TextStyle(fontSize: 40));
  }
}

class _CenteredLabel extends StatelessWidget {
  const _CenteredLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: ShadTheme.of(context).colorScheme.mutedForeground,
        ),
      ),
    );
  }
}
