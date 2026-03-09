class ChatModel {
  final String id;
  final String type;
  final String? title;
  final String? description;
  final String? username;
  final String? photoUrl;
  final bool isPublic;
  final String? createdBy;
  final String? lastMessageId;
  final DateTime? lastMessageAt;
  final int memberCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ChatModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.username,
    required this.photoUrl,
    required this.isPublic,
    required this.createdBy,
    required this.lastMessageId,
    required this.lastMessageAt,
    required this.memberCount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      username: json['username'] as String?,
      photoUrl: json['photo_url'] as String?,
      isPublic: (json['is_public'] as bool?) ?? false,
      createdBy: json['created_by'] as String?,
      lastMessageId: json['last_message_id'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : null,
      memberCount: (json['member_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}