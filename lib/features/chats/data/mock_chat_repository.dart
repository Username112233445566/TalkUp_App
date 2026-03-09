import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../models/attachment_model.dart';
import '../../../models/chat_member_model.dart';
import '../../../models/chat_model.dart';
import '../../../models/message_model.dart';
import '../../../models/mock_data_bundle.dart';
import '../../../models/user_model.dart';

class ChatListItemModel {
  final String chatId;
  final String title;
  final String subtitle;
  final String time;
  final bool isOnline;
  final int unreadCount;
  final String chatType;
  final DateTime? lastMessageCreatedAt;

  const ChatListItemModel({
    required this.chatId,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isOnline,
    required this.unreadCount,
    required this.chatType,
    required this.lastMessageCreatedAt,
  });
}

class ChatMessageViewModel {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final bool isMine;
  final String type;
  final String? text;
  final String? caption;
  final String status;
  final bool isEdited;
  final DateTime createdAt;
  final String time;
  final String? replyPreview;
  final List<AttachmentModel> attachments;

  const ChatMessageViewModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.isMine,
    required this.type,
    required this.text,
    required this.caption,
    required this.status,
    required this.isEdited,
    required this.createdAt,
    required this.time,
    required this.replyPreview,
    required this.attachments,
  });
}

class ChatDetailsModel {
  final String chatId;
  final String title;
  final String subtitle;
  final bool isOnline;
  final String chatType;
  final List<ChatMessageViewModel> messages;

  const ChatDetailsModel({
    required this.chatId,
    required this.title,
    required this.subtitle,
    required this.isOnline,
    required this.chatType,
    required this.messages,
  });
}

class MockChatRepository {
  Future<MockDataBundle> loadBundle() async {
    final jsonString = await rootBundle.loadString('lib/mock/mock_data.json');
    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    return MockDataBundle.fromJson(jsonMap);
  }

  Future<List<ChatListItemModel>> loadChatListItems() async {
    final bundle = await loadBundle();

    final items = bundle.chats.map((chat) {
      final lastMessage = _findLastMessage(bundle.messages, chat);
      final currentMember = _findChatMember(
        members: bundle.chatMembers,
        chatId: chat.id,
        userId: bundle.currentUserId,
      );

      return ChatListItemModel(
        chatId: chat.id,
        title: _resolveChatTitle(
          chat: chat,
          currentUserId: bundle.currentUserId,
          users: bundle.users,
          members: bundle.chatMembers,
        ),
        subtitle: _buildLastMessageSubtitle(
          message: lastMessage,
          attachments: bundle.attachments,
          users: bundle.users,
        ),
        time: _formatTime(lastMessage?.createdAt ?? chat.lastMessageAt),
        isOnline: _resolveChatOnlineStatus(
          chat: chat,
          currentUserId: bundle.currentUserId,
          users: bundle.users,
          members: bundle.chatMembers,
        ),
        unreadCount: currentMember?.unreadCount ?? 0,
        chatType: chat.type,
        lastMessageCreatedAt: lastMessage?.createdAt ?? chat.lastMessageAt,
      );
    }).toList();

    items.sort((a, b) {
      final aTime = a.lastMessageCreatedAt;
      final bTime = b.lastMessageCreatedAt;

      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;

      return bTime.compareTo(aTime);
    });

    return items;
  }

  Future<ChatDetailsModel> loadChatDetails(String chatId) async {
    final bundle = await loadBundle();

    final chat = bundle.chats.firstWhere((item) => item.id == chatId);

    final title = _resolveChatTitle(
      chat: chat,
      currentUserId: bundle.currentUserId,
      users: bundle.users,
      members: bundle.chatMembers,
    );

    final subtitle = _resolveChatSubtitle(
      chat: chat,
      currentUserId: bundle.currentUserId,
      users: bundle.users,
      members: bundle.chatMembers,
    );

    final isOnline = _resolveChatOnlineStatus(
      chat: chat,
      currentUserId: bundle.currentUserId,
      users: bundle.users,
      members: bundle.chatMembers,
    );

    final messages = bundle.messages
        .where((message) => message.chatId == chatId && message.deletedAt == null)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final viewMessages = messages.map((message) {
      final sender = _findUser(bundle.users, message.senderId);
      final replyMessage = message.replyToMessageId == null
          ? null
          : _findMessageById(bundle.messages, message.replyToMessageId!);

      final replyPreview = replyMessage == null
          ? null
          : _buildReplyPreview(
        message: replyMessage,
        attachments: bundle.attachments,
      );

      final attachments = bundle.attachments
          .where((attachment) => attachment.messageId == message.id)
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      return ChatMessageViewModel(
        id: message.id,
        chatId: message.chatId,
        senderId: message.senderId ?? '',
        senderName: sender?.displayName ?? 'Unknown',
        isMine: message.senderId == bundle.currentUserId,
        type: message.type,
        text: message.text,
        caption: message.caption,
        status: message.status,
        isEdited: message.isEdited,
        createdAt: message.createdAt,
        time: _formatTime(message.createdAt),
        replyPreview: replyPreview,
        attachments: attachments,
      );
    }).toList();

    return ChatDetailsModel(
      chatId: chat.id,
      title: title,
      subtitle: subtitle,
      isOnline: isOnline,
      chatType: chat.type,
      messages: viewMessages,
    );
  }

  MessageModel? _findLastMessage(List<MessageModel> messages, ChatModel chat) {
    if (chat.lastMessageId != null) {
      for (final message in messages) {
        if (message.id == chat.lastMessageId) {
          return message;
        }
      }
    }

    final chatMessages = messages.where((m) => m.chatId == chat.id).toList();
    if (chatMessages.isEmpty) return null;

    chatMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return chatMessages.first;
  }

  ChatMemberModel? _findChatMember({
    required List<ChatMemberModel> members,
    required String chatId,
    required String userId,
  }) {
    for (final member in members) {
      if (member.chatId == chatId && member.userId == userId) {
        return member;
      }
    }
    return null;
  }

  UserModel? _findUser(List<UserModel> users, String? userId) {
    if (userId == null) return null;

    for (final user in users) {
      if (user.id == userId) return user;
    }

    return null;
  }

  MessageModel? _findMessageById(List<MessageModel> messages, String id) {
    for (final message in messages) {
      if (message.id == id) return message;
    }
    return null;
  }

  String _resolveChatTitle({
    required ChatModel chat,
    required String currentUserId,
    required List<UserModel> users,
    required List<ChatMemberModel> members,
  }) {
    if (chat.type != 'private') {
      return chat.title ?? 'Untitled chat';
    }

    final otherUser = _findOtherUser(
      chat: chat,
      currentUserId: currentUserId,
      users: users,
      members: members,
    );

    return otherUser?.displayName ?? 'Private chat';
  }

  String _resolveChatSubtitle({
    required ChatModel chat,
    required String currentUserId,
    required List<UserModel> users,
    required List<ChatMemberModel> members,
  }) {
    if (chat.type == 'private') {
      final otherUser = _findOtherUser(
        chat: chat,
        currentUserId: currentUserId,
        users: users,
        members: members,
      );

      if (otherUser == null) return 'Нет данных';

      if (otherUser.isOnline) return 'online';

      if (otherUser.lastSeenAt == null) return 'offline';

      return 'был(а) в сети в ${_formatTime(otherUser.lastSeenAt)}';
    }

    final memberCount = members
        .where((member) => member.chatId == chat.id && member.leftAt == null)
        .length;

    return '$memberCount участников';
  }

  UserModel? _findOtherUser({
    required ChatModel chat,
    required String currentUserId,
    required List<UserModel> users,
    required List<ChatMemberModel> members,
  }) {
    final chatUsers = members
        .where((member) => member.chatId == chat.id)
        .map((member) => member.userId)
        .toList();

    String otherUserId = '';
    for (final id in chatUsers) {
      if (id != currentUserId) {
        otherUserId = id;
        break;
      }
    }

    if (otherUserId.isEmpty) return null;

    return _findUser(users, otherUserId);
  }

  bool _resolveChatOnlineStatus({
    required ChatModel chat,
    required String currentUserId,
    required List<UserModel> users,
    required List<ChatMemberModel> members,
  }) {
    if (chat.type != 'private') return false;

    final otherUser = _findOtherUser(
      chat: chat,
      currentUserId: currentUserId,
      users: users,
      members: members,
    );

    return otherUser?.isOnline ?? false;
  }

  String _buildLastMessageSubtitle({
    required MessageModel? message,
    required List<AttachmentModel> attachments,
    required List<UserModel> users,
  }) {
    if (message == null) return 'Нет сообщений';

    final sender = _findUser(users, message.senderId);
    final prefix = sender == null ? '' : '${sender.displayName}: ';

    if ((message.text ?? '').trim().isNotEmpty) {
      return '$prefix${message.text}';
    }

    final messageAttachments =
    attachments.where((item) => item.messageId == message.id).toList();

    if (message.type == 'image' || messageAttachments.any((a) => a.fileType == 'image')) {
      return '${prefix}📷 Фото';
    }

    if (message.type == 'voice' || messageAttachments.any((a) => a.fileType == 'voice')) {
      return '${prefix}🎤 Голосовое сообщение';
    }

    if (message.type == 'file' || messageAttachments.any((a) => a.fileType == 'file')) {
      return '${prefix}📎 Файл';
    }

    if (message.type == 'video' || messageAttachments.any((a) => a.fileType == 'video')) {
      return '${prefix}🎬 Видео';
    }

    return '${prefix}Сообщение';
  }

  String _buildReplyPreview({
    required MessageModel message,
    required List<AttachmentModel> attachments,
  }) {
    if ((message.text ?? '').trim().isNotEmpty) {
      return message.text!;
    }

    final messageAttachments =
    attachments.where((item) => item.messageId == message.id).toList();

    if (message.type == 'image' || messageAttachments.any((a) => a.fileType == 'image')) {
      return 'Фото';
    }

    if (message.type == 'voice' || messageAttachments.any((a) => a.fileType == 'voice')) {
      return 'Голосовое сообщение';
    }

    if (message.type == 'file' || messageAttachments.any((a) => a.fileType == 'file')) {
      return 'Файл';
    }

    if (message.type == 'video' || messageAttachments.any((a) => a.fileType == 'video')) {
      return 'Видео';
    }

    return 'Сообщение';
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';

    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}