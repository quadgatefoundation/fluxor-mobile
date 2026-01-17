import 'message_type.dart';

/// Message - Data structure representing a single message
/// Compatible with Android/Kotlin and Swift implementations
class Message {
  final String text;
  final bool isSent;
  final MessageType messageType;
  final int timestamp;

  Message({
    required this.text,
    required this.isSent,
    this.messageType = MessageType.shortMessage,
    int? timestamp,
  }) : timestamp = timestamp ?? DateTime.now().millisecondsSinceEpoch;

  Message copyWith({
    String? text,
    bool? isSent,
    MessageType? messageType,
    int? timestamp,
  }) {
    return Message(
      text: text ?? this.text,
      isSent: isSent ?? this.isSent,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isSent': isSent,
      'messageType': messageType.value,
      'timestamp': timestamp,
    };
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      text: json['text'] as String,
      isSent: json['isSent'] as bool,
      messageType: MessageType.fromValue(json['messageType'] as int? ?? 0),
      timestamp: json['timestamp'] as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Message &&
        other.text == text &&
        other.isSent == isSent &&
        other.messageType == messageType &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return Object.hash(text, isSent, messageType, timestamp);
  }

  @override
  String toString() {
    return 'Message(text: $text, isSent: $isSent, messageType: $messageType, timestamp: $timestamp)';
  }
}
