class MessageModel {
  final String id;
  final String chatId;
  final String? senderId;
  final String senderType;
  final String? replyToMessageId;
  final String? forwardedFromMessageId;
  final String type;
  final String? text;
  final String? caption;
  final String? metadataJson;
  final bool isEdited;
  final DateTime createdAt;
  final DateTime? editedAt;
  final DateTime? deletedAt;
  final String status;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderType,
    required this.replyToMessageId,
    required this.forwardedFromMessageId,
    required this.type,
    required this.text,
    required this.caption,
    required this.metadataJson,
    required this.isEdited,
    required this.createdAt,
    required this.editedAt,
    required this.deletedAt,
    required this.status,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['chat_id'] as String,
      senderId: json['sender_id'] as String?,
      senderType: (json['sender_type'] as String?) ?? 'user',
      replyToMessageId: json['reply_to_message_id'] as String?,
      forwardedFromMessageId: json['forwarded_from_message_id'] as String?,
      type: json['type'] as String,
      text: json['text'] as String?,
      caption: json['caption'] as String?,
      metadataJson: json['metadata_json'] as String?,
      isEdited: (json['is_edited'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      editedAt: json['edited_at'] != null
          ? DateTime.parse(json['edited_at'] as String)
          : null,
      deletedAt: json['deleted_at'] != null
          ? DateTime.parse(json['deleted_at'] as String)
          : null,
      status: (json['status'] as String?) ?? 'sent',
    );
  }
}