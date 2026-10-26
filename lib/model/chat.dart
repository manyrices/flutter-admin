
// ============================================================
// 枚举
// ============================================================

import 'dart:convert';

/// 消息发送状态
enum MessageStatus {
  sending,   // 发送中
  sent,      // 已发送
  delivered, // 已送达
  read,      // 已读
  failed;    // 发送失败

  static MessageStatus fromString(String? value) {
    return MessageStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MessageStatus.sent,
    );
  }
}

// ============================================================
// 会话相关
// ============================================================

/// 会话参与者
class Participant {
  final String id;
  final String name;
  final String avatar;

  const Participant({
    required this.id,
    required this.name,
    required this.avatar,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String,
      name: json['name'] as String,
      avatar: json['avatar'] as String,
    );
  }
}

/// 会话元信息
class Conversation {
  final String id;
  final String type; // single / group
  final String title;
  final String avatar;
  final List<Participant> participants;

  const Conversation({
    required this.id,
    required this.type,
    required this.title,
    required this.avatar,
    required this.participants,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      avatar: json['avatar'] as String,
      participants: (json['participants'] as List)
          .map((e) => Participant.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// 根据 id 查找参与者
  Participant? participantById(String id) {
    for (final p in participants) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// 分页信息
class PagingInfo {
  final bool hasMoreHistory;
  final String? oldestCursor;
  final int pageSize;

  const PagingInfo({
    required this.hasMoreHistory,
    required this.oldestCursor,
    required this.pageSize,
  });

  factory PagingInfo.fromJson(Map<String, dynamic> json) {
    return PagingInfo(
      hasMoreHistory: json['hasMoreHistory'] as bool? ?? false,
      oldestCursor: json['oldestCursor'] as String?,
      pageSize: json['pageSize'] as int? ?? 30,
    );
  }
}

// ============================================================
// 消息内容载荷（payload）
// ============================================================

/// 文本消息载荷
class TextPayload {
  final String text;

  const TextPayload({required this.text});

  factory TextPayload.fromJson(Map<String, dynamic> json) {
    return TextPayload(text: json['text'] as String? ?? '');
  }
}

/// 图片消息载荷
class ImagePayload {
  final String url;
  final String? localPath;
  final double? width;
  final double? height;
  final String? thumbUrl;

  const ImagePayload({
    required this.url,
    this.localPath,
    this.width,
    this.height,
    this.thumbUrl,
  });

  factory ImagePayload.fromJson(Map<String, dynamic> json) {
    return ImagePayload(
      url: json['url'] as String,
      localPath: json['localPath'] as String?,
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      thumbUrl: json['thumbUrl'] as String?,
    );
  }
}

/// Emoji 消息载荷
class EmojiPayload {
  final String code;
  final String label;

  const EmojiPayload({required this.code, required this.label});

  factory EmojiPayload.fromJson(Map<String, dynamic> json) {
    return EmojiPayload(
      code: json['code'] as String? ?? '',
      label: json['label'] as String? ?? '',
    );
  }
}

/// 系统消息载荷
class SystemPayload {
  final String text;

  const SystemPayload({required this.text});

  factory SystemPayload.fromJson(Map<String, dynamic> json) {
    return SystemPayload(text: json['text'] as String? ?? '');
  }
}

/// 日期分隔载荷
class DateHeaderPayload {
  final String label;

  const DateHeaderPayload({required this.label});

  factory DateHeaderPayload.fromJson(Map<String, dynamic> json) {
    return DateHeaderPayload(label: json['label'] as String? ?? '');
  }
}

// ============================================================
// 消息（sealed class + 子类）
// ============================================================

/// 所有聊天条目（含消息与日期分隔）的基类
sealed class ChatMessage {
  /// 唯一标识，用作 ListView 的 key
  final String id;

  /// 消息类型字符串：text / image / emoji / system / date_header
  final String type;

  /// 发送时间（毫秒时间戳）
  final int timestamp;

  /// 发送者 id；日期分隔与系统消息可为 "system"
  final String senderId;

  /// 发送状态
  final MessageStatus status;

  /// 引用回复的目标消息 id
  final String? replyToId;

  const ChatMessage({
    required this.id,
    required this.type,
    required this.timestamp,
    required this.senderId,
    required this.status,
    this.replyToId,
  });

  /// 根据 type 分发到具体子类
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final payload = (json['payload'] as Map?)?.cast<String, dynamic>() ?? {};

    switch (type) {
      case 'text':
        return TextMessage.fromJson(json, payload);
      case 'image':
        return ImageMessage.fromJson(json, payload);
      case 'emoji':
        return EmojiMessage.fromJson(json, payload);
      case 'system':
        return SystemMessage.fromJson(json, payload);
      case 'date_header':
        return DateHeaderMessage.fromJson(json, payload);
      default:
        throw FormatException('未知的消息类型: $type');
    }
  }

  /// 转为 JSON（用于本地持久化/调试）
  Map<String, dynamic> toJson();

  /// 是否为日期分隔条目
  bool get isDateHeader => this is DateHeaderMessage;

  /// 是否为系统消息
  bool get isSystem => this is SystemMessage;

  /// 是否为普通消息（有气泡）
  bool get isNormalMessage =>
      this is TextMessage || this is ImageMessage || this is EmojiMessage;
}

/// 文本消息
class TextMessage extends ChatMessage {
  final TextPayload payload;

  const TextMessage({
    required super.id,
    required super.timestamp,
    required super.senderId,
    required super.status,
    super.replyToId,
    required this.payload,
  }) : super(type: 'text');

  factory TextMessage.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> payload,
  ) {
    return TextMessage(
      id: json['id'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      senderId: json['senderId'] as String? ?? '',
      status: MessageStatus.fromString(json['status'] as String?),
      replyToId: json['replyToId'] as String?,
      payload: TextPayload.fromJson(payload),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'senderId': senderId,
        'timestamp': timestamp,
        'status': status.name,
        'replyToId': replyToId,
        'payload': {'text': payload.text},
      };
}

/// 图片消息
class ImageMessage extends ChatMessage {
  final ImagePayload payload;

  const ImageMessage({
    required super.id,
    required super.timestamp,
    required super.senderId,
    required super.status,
    super.replyToId,
    required this.payload,
  }) : super(type: 'image');

  factory ImageMessage.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> payload,
  ) {
    return ImageMessage(
      id: json['id'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      senderId: json['senderId'] as String? ?? '',
      status: MessageStatus.fromString(json['status'] as String?),
      replyToId: json['replyToId'] as String?,
      payload: ImagePayload.fromJson(payload),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'senderId': senderId,
        'timestamp': timestamp,
        'status': status.name,
        'replyToId': replyToId,
        'payload': {
          'url': payload.url,
          'localPath': payload.localPath,
          'width': payload.width,
          'height': payload.height,
          'thumbUrl': payload.thumbUrl,
        },
      };
}

/// Emoji 消息
class EmojiMessage extends ChatMessage {
  final EmojiPayload payload;

  const EmojiMessage({
    required super.id,
    required super.timestamp,
    required super.senderId,
    required super.status,
    super.replyToId,
    required this.payload,
  }) : super(type: 'emoji');

  factory EmojiMessage.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> payload,
  ) {
    return EmojiMessage(
      id: json['id'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      senderId: json['senderId'] as String? ?? '',
      status: MessageStatus.fromString(json['status'] as String?),
      replyToId: json['replyToId'] as String?,
      payload: EmojiPayload.fromJson(payload),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'senderId': senderId,
        'timestamp': timestamp,
        'status': status.name,
        'replyToId': replyToId,
        'payload': {'code': payload.code, 'label': payload.label},
      };
}

/// 系统消息（如"你撤回了一条消息"）
class SystemMessage extends ChatMessage {
  final SystemPayload payload;

  const SystemMessage({
    required super.id,
    required super.timestamp,
    required super.status,
    required this.payload,
  })  : super(type: 'system', senderId: 'system');

  factory SystemMessage.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> payload,
  ) {
    return SystemMessage(
      id: json['id'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      status: MessageStatus.fromString(json['status'] as String?),
      payload: SystemPayload.fromJson(payload),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'senderId': senderId,
        'timestamp': timestamp,
        'status': status.name,
        'payload': {'text': payload.text},
      };
}

/// 日期分隔条目（渲染为列表中的独立项，不是真实消息）
class DateHeaderMessage extends ChatMessage {
  final DateHeaderPayload payload;

  const DateHeaderMessage({
    required super.id,
    required super.timestamp,
    required this.payload,
  })  : super(type: 'date_header', senderId: 'system', status: MessageStatus.sent);

  factory DateHeaderMessage.fromJson(
    Map<String, dynamic> json,
    Map<String, dynamic> payload,
  ) {
    return DateHeaderMessage(
      id: json['id'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      payload: DateHeaderPayload.fromJson(payload),
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'timestamp': timestamp,
        'payload': {'label': payload.label},
      };
}

// ============================================================
// 会话整体数据（对应 JSON 根对象）
// ============================================================

/// 会话完整数据，对应 mock JSON 的根结构
class ChatSession {
  final String sessionId;
  final Conversation conversation;
  final String currentUserId;
  final PagingInfo paging;
  final List<ChatMessage> messages;

  const ChatSession({
    required this.sessionId,
    required this.conversation,
    required this.currentUserId,
    required this.paging,
    required this.messages,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      sessionId: json['sessionId'] as String,
      conversation: Conversation.fromJson(
        (json['conversation'] as Map).cast<String, dynamic>(),
      ),
      currentUserId: json['currentUserId'] as String,
      paging: PagingInfo.fromJson(
        (json['paging'] as Map).cast<String, dynamic>(),
      ),
      messages: (json['messages'] as List)
          .map((e) => ChatMessage.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  /// 解析原始 JSON 字符串
  factory ChatSession.fromRawJson(String raw) {
    return ChatSession.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  /// 判断某条消息是否由当前用户发送
  bool isMine(ChatMessage message) => message.senderId == currentUserId;

  /// 按 id 查找消息
  ChatMessage? messageById(String id) {
    for (final m in messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// 深拷贝并替换某条消息（用于乐观更新：sending -> sent 等）
  ChatSession copyWithMessage(ChatMessage updated) {
    return ChatSession(
      sessionId: sessionId,
      conversation: conversation,
      currentUserId: currentUserId,
      paging: paging,
      messages: messages
          .map((m) => m.id == updated.id ? updated : m)
          .toList(),
    );
  }
}