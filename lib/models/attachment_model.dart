class AttachmentModel {
  final String id;
  final String messageId;
  final String fileType;
  final String fileUrl;
  final String? thumbnailUrl;
  final String? storageKey;
  final String? fileName;
  final String? mimeType;
  final int? fileSize;
  final int? durationSeconds;
  final int? width;
  final int? height;
  final int sortOrder;
  final DateTime createdAt;

  const AttachmentModel({
    required this.id,
    required this.messageId,
    required this.fileType,
    required this.fileUrl,
    required this.thumbnailUrl,
    required this.storageKey,
    required this.fileName,
    required this.mimeType,
    required this.fileSize,
    required this.durationSeconds,
    required this.width,
    required this.height,
    required this.sortOrder,
    required this.createdAt,
  });

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(
      id: json['id'] as String,
      messageId: json['message_id'] as String,
      fileType: json['file_type'] as String,
      fileUrl: json['file_url'] as String,
      thumbnailUrl: json['thumbnail_url'] as String?,
      storageKey: json['storage_key'] as String?,
      fileName: json['file_name'] as String?,
      mimeType: json['mime_type'] as String?,
      fileSize: (json['file_size'] as num?)?.toInt(),
      durationSeconds: (json['duration_seconds'] as num?)?.toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}