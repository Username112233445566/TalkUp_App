import 'package:flutter/material.dart';

import '../data/mock_chat_repository.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;

  const ChatScreen({
    super.key,
    required this.chatId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final MockChatRepository _repository = MockChatRepository();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late Future<ChatDetailsModel> _futureChat;
  final List<ChatMessageViewModel> _localMessages = [];

  @override
  void initState() {
    super.initState();
    _futureChat = _repository.loadChatDetails(widget.chatId);
  }

  Future<void> _reloadChat() async {
    setState(() {
      _futureChat = _repository.loadChatDetails(widget.chatId);
      _localMessages.clear();
    });

    await _futureChat;
  }

  void _sendMessage(ChatDetailsModel chat) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();

    final localMessage = ChatMessageViewModel(
      id: 'local_${now.microsecondsSinceEpoch}',
      chatId: chat.chatId,
      senderId: 'local_me',
      senderName: 'Вы',
      isMine: true,
      type: 'text',
      text: text,
      caption: null,
      status: 'sent',
      isEdited: false,
      createdAt: now,
      time: _formatTime(now),
      replyPreview: null,
      attachments: const [],
    );

    setState(() {
      _localMessages.add(localMessage);
    });

    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ChatDetailsModel>(
      future: _futureChat,
      builder: (context, snapshot) {
        final title = snapshot.data?.title ?? 'Чат';

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (snapshot.hasData)
                  Text(
                    snapshot.data!.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          body: _buildBody(snapshot),
        );
      },
    );
  }

  Widget _buildBody(AsyncSnapshot<ChatDetailsModel> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Ошибка загрузки чата: ${snapshot.error}',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final chat = snapshot.data;
    if (chat == null) {
      return const Center(
        child: Text('Чат не найден'),
      );
    }

    final allMessages = [...chat.messages, ..._localMessages]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reloadChat,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: allMessages.length,
              itemBuilder: (context, index) {
                final message = allMessages[index];
                final showSenderName = !message.isMine && chat.chatType != 'private';

                return _MessageBubble(
                  message: message,
                  showSenderName: showSenderName,
                );
              },
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Введите сообщение',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _sendMessage(chat),
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessageViewModel message;
  final bool showSenderName;

  const _MessageBubble({
    required this.message,
    required this.showSenderName,
  });

  @override
  Widget build(BuildContext context) {
    final alignment =
    message.isMine ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor =
    message.isMine ? Colors.blue.shade100 : Colors.grey.shade200;
    final crossAxis =
    message.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: crossAxis,
            children: [
              if (showSenderName)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    message.senderName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              if (message.replyPreview != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message.replyPreview!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              if (message.attachments.isNotEmpty) ...[
                ...message.attachments.map(
                      (attachment) => Container(
                    width: 220,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(_iconForAttachment(attachment.fileType)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            attachment.fileName ?? attachment.fileType,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              if ((message.text ?? '').isNotEmpty)
                Text(
                  message.text!,
                  style: const TextStyle(fontSize: 15),
                ),
              if ((message.caption ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    message.caption!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.time,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  if (message.isEdited)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        'изменено',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  if (message.isMine)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Icon(
                        _iconForStatus(message.status),
                        size: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconForAttachment(String type) {
    switch (type) {
      case 'image':
        return Icons.image_outlined;
      case 'video':
        return Icons.videocam_outlined;
      case 'voice':
        return Icons.mic_none;
      case 'file':
      default:
        return Icons.attach_file;
    }
  }

  static IconData _iconForStatus(String status) {
    switch (status) {
      case 'read':
        return Icons.done_all;
      case 'delivered':
        return Icons.done_all;
      case 'sent':
      default:
        return Icons.done;
    }
  }
}