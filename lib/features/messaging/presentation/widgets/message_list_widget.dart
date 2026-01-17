import 'package:flutter/material.dart';
import '../../domain/models/message.dart';
import 'message_bubble_widget.dart';

/// MessageListWidget - Displays a list of messages
/// Automatically scrolls to bottom on new messages
class MessageListWidget extends StatefulWidget {
  final Stream<List<Message>> messagesStream;
  final List<Message> initialMessages;

  const MessageListWidget({
    super.key,
    required this.messagesStream,
    this.initialMessages = const [],
  });

  @override
  State<MessageListWidget> createState() => _MessageListWidgetState();
}

class _MessageListWidgetState extends State<MessageListWidget> {
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];

  @override
  void initState() {
    super.initState();
    _messages = widget.initialMessages;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Message>>(
      stream: widget.messagesStream,
      initialData: _messages,
      builder: (context, snapshot) {
        final messages = snapshot.data ?? [];

        // Scroll to bottom when messages change
        if (messages.length != _messages.length) {
          _messages = messages;
          _scrollToBottom();
        }

        if (messages.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            final prevMessage = index > 0 ? messages[index - 1] : null;
            final isCompact = prevMessage != null &&
                prevMessage.isSent == message.isSent &&
                (message.timestamp - prevMessage.timestamp) < 60000;

            return MessageBubbleWidget(
              message: message,
              isCompact: isCompact,
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No messages yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start a conversation by typing a message',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
