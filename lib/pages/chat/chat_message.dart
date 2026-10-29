import 'dart:async';
import 'dart:convert';

import 'package:admin/api/chat.dart';
import 'package:admin/model/chat.dart';
import 'package:admin/model/user_info.dart';
import 'package:admin/widget/feed_placeholder.dart';
import 'package:admin/widget/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// 当前会话的消息列表。
class ChatMessageList extends StatefulWidget {
  const ChatMessageList({super.key});

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  late Future<ChatSession> _sessionFuture;
  final ScrollController _scrollController = ScrollController();
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _loadSession();
  }

  @override
  void dispose() {
    _disconnect();
    _scrollController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _sessionFuture = _loadSession());
  }

  /// 拉取会话，成功后建立实时连接。失败时由 FutureBuilder 展示重试入口。
  Future<ChatSession> _loadSession() async {
    _disconnect();
    final session = await getChatSession();
    // 请求期间页面可能已销毁，此时不再建立连接。
    if (mounted) _connect(session.messages);
    return session;
  }

  void _connect(List<ChatMessage> messages) {
    final channel = WebSocketChannel.connect(chatWebSocketUri);
    _channel = channel;
    _sub = channel.stream.listen(
      (raw) {
        final message = _decodeMessage(raw);
        if (message == null || !mounted) return;
        setState(() => messages.add(message));
        _scrollToBottom();
      },
      onError: (Object error, StackTrace stackTrace) =>
          debugPrint('聊天 WebSocket 异常: $error'),
      onDone: () => debugPrint('聊天 WebSocket 已关闭'),
    );
  }

  void _disconnect() {
    unawaited(_sub?.cancel());
    _sub = null;
    unawaited(_channel?.sink.close());
    _channel = null;
  }

  /// 解析一帧推送。单帧格式错误不应中断整个连接，因此直接丢弃。
  ChatMessage? _decodeMessage(dynamic raw) {
    if (raw is! String) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return ChatMessage.fromJson(json["data"]);
    } catch (error) {
      debugPrint('忽略无法解析的聊天消息: $error');
      return null;
    }
  }

  /// 等 ListView 完成布局后再滚到底部，否则拿到的还是旧的最大滚动距离。
  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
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
        return _MessageListView(
          session: snapshot.requireData,
          controller: _scrollController,
        );
      },
    );
  }
}

class _MessageListView extends StatefulWidget {
  const _MessageListView({required this.session, required this.controller});

  final ChatSession session;
  final ScrollController controller;

  @override
  State<_MessageListView> createState() => _MessageListViewState();
}

class _MessageListViewState extends State<_MessageListView> {
  @override
  void initState() {
    super.initState();
    // 首次进入定位到最新一条消息，而不是历史顶部。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.controller.hasClients) return;
      widget.controller.jumpTo(widget.controller.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.session.messages;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: ListView.separated(
        controller: widget.controller,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        itemCount: messages.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final message = messages[index];
          return _MessageItem(
            key: ValueKey(message.id),
            session: widget.session,
            message: message,
          );
        },
      ),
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
