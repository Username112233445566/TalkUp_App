class ChatMemberModel {
  final String chatId;
  final String userId;
  final String role;
  final DateTime joinedAt;
  final DateTime? mutedUntil;
  final String? lastReadMessageId;
  final int unreadCount;
  final bool isArchived;
  final DateTime? leftAt;

  const ChatMemberModel({
    required this.chatId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.mutedUntil,
    required this.lastReadMessageId,
    required this.unreadCount,
    required this.isArchived,
    required this.leftAt,
  });

  factory ChatMemberModel.fromJson(Map<String, dynamic> json) {
    return ChatMemberModel(
      chatId: json['chat_id'] as String,
      userId: json['user_id'] as String,
      role: json['role'] as String,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      mutedUntil: json['muted_until'] != null
          ? DateTime.parse(json['muted_until'] as String)
          : null,
      lastReadMessageId: json['last_read_message_id'] as String?,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      isArchived: (json['is_archived'] as bool?) ?? false,
      leftAt: json['left_at'] != null
          ? DateTime.parse(json['left_at'] as String)
          : null,
    );
  }
}