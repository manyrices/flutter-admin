/// 未读消息接口的响应外层结构，对应 `{ "success": ..., "data": ... }`。
class UnreadCount {
  const UnreadCount({required this.success, this.data});

  /// 接口是否处理成功
  final bool success;

  /// 未读消息数据；接口失败时可能为 null
  final UnreadCountData? data;

  factory UnreadCount.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return UnreadCount(
      success: json['success'] as bool? ?? false,
      data: rawData is Map<String, dynamic>
          ? UnreadCountData.fromJson(rawData)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'data': data?.toJson(),
  };
}

/// 未读消息汇总数据。
class UnreadCountData {
  const UnreadCountData({required this.total, required this.conversations});

  /// 所有会话的未读消息总数
  final int total;

  /// 各会话的未读消息明细
  final List<UnreadConversation> conversations;

  factory UnreadCountData.fromJson(Map<String, dynamic> json) {
    final rawConversations = json['conversations'];
    return UnreadCountData(
      total: (json['total'] as num?)?.toInt() ?? 0,
      conversations: rawConversations is List
          ? rawConversations
                .whereType<Map<String, dynamic>>()
                .map(UnreadConversation.fromJson)
                .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'total': total,
    'conversations': conversations.map((x) => x.toJson()).toList(),
  };
}

/// 单个会话的未读数。
///
/// 注意：与 chat.dart 中的会话模型 `Conversation` 区分，后者是完整的会话信息。
class UnreadConversation {
  const UnreadConversation({
    required this.conversationId,
    required this.conversationType,
    required this.unreadCount,
  });

  /// 会话 id
  final String conversationId;

  /// 会话类型：single / group
  final String conversationType;

  /// 该会话的未读消息数
  final int unreadCount;

  /// 是否有未读消息
  bool get hasUnread => unreadCount > 0;

  factory UnreadConversation.fromJson(Map<String, dynamic> json) {
    return UnreadConversation(
      conversationId: json['conversation_id'] as String? ?? '',
      conversationType: json['conversation_type'] as String? ?? '',
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'conversation_id': conversationId,
    'conversation_type': conversationType,
    'unread_count': unreadCount,
  };
}
