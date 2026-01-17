import 'package:flutter/material.dart';
import '../../domain/models/message.dart';
import '../../domain/models/message_type.dart';

/// MessageBubbleWidget - Displays a single message bubble
/// Styled differently for sent/received messages and special types
class MessageBubbleWidget extends StatelessWidget {
  final Message message;
  final bool isCompact;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSocketMessage = message.text.startsWith('[Socket]');

    // Determine alignment based on message source
    CrossAxisAlignment alignment;
    if (message.isSent) {
      alignment = CrossAxisAlignment.end;
    } else if (isSocketMessage) {
      alignment = CrossAxisAlignment.center;
    } else {
      alignment = CrossAxisAlignment.start;
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isCompact ? 4 : 6,
      ),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: _getBubbleColor(context, isSocketMessage),
              borderRadius: _getBorderRadius(),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.messageType == MessageType.image)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image,
                            size: 16,
                            color: message.isSent
                                ? Colors.white70
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Image',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: message.isSent
                                  ? Colors.white70
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    message.text,
                    style: TextStyle(
                      fontSize: 15,
                      color: message.isSent ? Colors.white : Colors.black87,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTimestamp(message.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: message.isSent
                          ? Colors.white60
                          : Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBubbleColor(BuildContext context, bool isSocketMessage) {
    final theme = Theme.of(context);
    
    if (message.isSent) {
      return theme.colorScheme.primary;
    } else if (isSocketMessage) {
      return theme.colorScheme.tertiaryContainer;
    } else {
      return theme.colorScheme.surfaceContainerHighest;
    }
  }

  BorderRadius _getBorderRadius() {
    const radius = Radius.circular(18);
    const smallRadius = Radius.circular(4);

    if (message.isSent) {
      return const BorderRadius.only(
        topLeft: radius,
        topRight: radius,
        bottomLeft: radius,
        bottomRight: smallRadius,
      );
    } else {
      return const BorderRadius.only(
        topLeft: radius,
        topRight: radius,
        bottomLeft: smallRadius,
        bottomRight: radius,
      );
    }
  }

  String _formatTimestamp(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
