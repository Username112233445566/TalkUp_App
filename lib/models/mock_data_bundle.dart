import 'attachment_model.dart';
import 'chat_member_model.dart';
import 'chat_model.dart';
import 'message_model.dart';
import 'user_model.dart';

class MockDataBundle {
  final String currentUserId;
  final List<UserModel> users;
  final List<ChatModel> chats;
  final List<ChatMemberModel> chatMembers;
  final List<MessageModel> messages;
  final List<AttachmentModel> attachments;

  const MockDataBundle({
    required this.currentUserId,
    required this.users,
    required this.chats,
    required this.chatMembers,
    required this.messages,
    required this.attachments,
  });

  factory MockDataBundle.fromJson(Map<String, dynamic> json) {
    return MockDataBundle(
      currentUserId: json['current_user_id'] as String,
      users: (json['users'] as List<dynamic>)
          .map((item) => UserModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      chats: (json['chats'] as List<dynamic>)
          .map((item) => ChatModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      chatMembers: (json['chat_members'] as List<dynamic>)
          .map((item) => ChatMemberModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      messages: (json['messages'] as List<dynamic>)
          .map((item) => MessageModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      attachments: (json['attachments'] as List<dynamic>? ?? [])
          .map((item) => AttachmentModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}