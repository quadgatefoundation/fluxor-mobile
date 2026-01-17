/// MessageType - Enumeration of message types
/// Matches the Android/Kotlin MessageType enum for binary compatibility
enum MessageType {
  shortMessage(0),
  longMessage(1),
  image(2),
  video(3);

  final int value;
  const MessageType(this.value);

  static MessageType fromValue(int value) {
    return MessageType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MessageType.shortMessage,
    );
  }
}
