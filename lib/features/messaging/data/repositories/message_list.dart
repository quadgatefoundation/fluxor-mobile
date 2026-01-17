import 'dart:async';
import '../../domain/models/message.dart';
import '../datasources/message_storage.dart';

/// MessageList - Manages a list of messages with thread-safe operations
/// Compatible with the Android/Kotlin implementation
class MessageList {
  final List<Message> _messages = [];
  final MessageStorage? _storage;
  final StreamController<List<Message>> _messagesController =
      StreamController<List<Message>>.broadcast();

  MessageList({MessageStorage? storage}) : _storage = storage;

  /// Stream of messages for reactive UI updates
  Stream<List<Message>> get messagesStream => _messagesController.stream;

  /// Get all messages
  List<Message> getAll() => List.unmodifiable(_messages);

  /// Get message at index
  Message get(int index) => _messages[index];

  /// Add a message to the list
  Future<void> add(Message message) async {
    _messages.add(message);
    _notifyListeners();
    await _saveToStorage();
  }

  /// Add a message at a specific position
  Future<void> addAt(int index, Message message) async {
    _messages.insert(index, message);
    _notifyListeners();
    await _saveToStorage();
  }

  /// Remove a message
  Future<bool> remove(Message message) async {
    final result = _messages.remove(message);
    if (result) {
      _notifyListeners();
      await _saveToStorage();
    }
    return result;
  }

  /// Remove message at index
  Future<Message?> removeAt(int index) async {
    if (index < 0 || index >= _messages.length) return null;
    final message = _messages.removeAt(index);
    _notifyListeners();
    await _saveToStorage();
    return message;
  }

  /// Clear all messages
  Future<void> clear() async {
    _messages.clear();
    _notifyListeners();
    await _saveToStorage();
  }

  /// Load messages from storage
  Future<void> loadFromStorage() async {
    if (_storage != null) {
      final storedMessages = await _storage!.loadMessages();
      _messages.clear();
      _messages.addAll(storedMessages);
      _notifyListeners();
    }
  }

  /// Save messages to storage
  Future<void> _saveToStorage() async {
    if (_storage != null) {
      await _storage!.saveMessages(_messages);
    }
  }

  /// Clear messages from storage
  Future<void> clearStorage() async {
    if (_storage != null) {
      await _storage!.clearMessages();
    }
  }

  /// Get the size of the message list
  int size() => _messages.length;

  /// Check if the list is empty
  bool isEmpty() => _messages.isEmpty;

  /// Check if the list is not empty
  bool isNotEmpty() => _messages.isNotEmpty;

  /// Get messages filtered by a predicate
  List<Message> filter(bool Function(Message) predicate) {
    return _messages.where(predicate).toList();
  }

  /// Get messages sent by the user
  List<Message> getSentMessages() {
    return _messages.where((m) => m.isSent).toList();
  }

  /// Get messages received (not sent by user)
  List<Message> getReceivedMessages() {
    return _messages.where((m) => !m.isSent).toList();
  }

  /// Get the last message
  Message? getLast() {
    return _messages.isNotEmpty ? _messages.last : null;
  }

  /// Get the first message
  Message? getFirst() {
    return _messages.isNotEmpty ? _messages.first : null;
  }

  /// Get messages within a time range
  List<Message> getMessagesBetween(int startTime, int endTime) {
    return _messages
        .where((m) => m.timestamp >= startTime && m.timestamp <= endTime)
        .toList();
  }

  /// Search messages by text
  List<Message> search(String query, {bool caseSensitive = false}) {
    final searchQuery = caseSensitive ? query : query.toLowerCase();
    return _messages.where((message) {
      final messageText =
          caseSensitive ? message.text : message.text.toLowerCase();
      return messageText.contains(searchQuery);
    }).toList();
  }

  /// Notify listeners of changes
  void _notifyListeners() {
    _messagesController.add(List.unmodifiable(_messages));
  }

  /// Dispose resources
  void dispose() {
    _messagesController.close();
  }
}
