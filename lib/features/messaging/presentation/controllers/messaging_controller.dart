import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../../domain/models/message.dart';
import '../../domain/models/message_type.dart';
import '../../domain/models/io_bridge_listener.dart';
import '../../data/datasources/message_storage.dart';
import '../../data/repositories/message_list.dart';

/// MessagingController - Controls the messaging feature
/// Handles message sending, receiving, and storage
class MessagingController with IoBridgeListenerMixin {
  static const int shortMessageThreshold = 1024;

  final MessageList _messageList;
  final StreamController<bool> _loadingController =
      StreamController<bool>.broadcast();

  bool _isLoading = false;

  MessagingController({MessageStorage? storage})
      : _messageList = MessageList(storage: storage ?? MessageStorage());

  /// Stream of messages
  Stream<List<Message>> get messagesStream => _messageList.messagesStream;

  /// Stream of loading state
  Stream<bool> get loadingStream => _loadingController.stream;

  /// Current loading state
  bool get isLoading => _isLoading;

  /// Get all messages
  List<Message> get messages => _messageList.getAll();

  /// Initialize the controller and load messages
  Future<void> initialize() async {
    await _messageList.loadFromStorage();
    
    // Add welcome message if no messages exist
    if (_messageList.isEmpty()) {
      await _messageList.add(Message(
        text: 'Hello! How can I help you today?',
        isSent: false,
        messageType: MessageType.shortMessage,
      ));
    }
  }

  /// Send a text message
  Future<void> sendMessage(String text) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) return;

    // Determine message type based on length
    final messageType = _determineMessageType(trimmedText);

    // Add user message
    await _messageList.add(Message(
      text: trimmedText,
      isSent: true,
      messageType: messageType,
    ));

    // Show loading
    _setLoading(true);

    // Simulate processing (in real app, this would go to native/server)
    await _processMessage(trimmedText);
  }

  /// Send an image
  Future<void> sendImage(Uint8List imageData) async {
    // Add user message with IMAGE type
    final sizeKb = imageData.length ~/ 1024;
    await _messageList.add(Message(
      text: '📷 Image selected ($sizeKb KB)',
      isSent: true,
      messageType: MessageType.image,
    ));

    // Show loading
    _setLoading(true);

    // Simulate image processing
    await _processImage(imageData);
  }

  /// Process a message and generate response
  Future<void> _processMessage(String text) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate a response (in real app, this would come from server)
    final response = _generateResponse(text);
    final messageType = _determineMessageType(response);

    await _messageList.add(Message(
      text: response,
      isSent: false,
      messageType: messageType,
    ));

    _setLoading(false);
  }

  /// Process an image
  Future<void> _processImage(Uint8List imageData) async {
    // Simulate image processing delay
    await Future.delayed(const Duration(milliseconds: 1200));

    await _messageList.add(Message(
      text: '✅ Image processing complete: ${imageData.length} bytes',
      isSent: false,
      messageType: MessageType.image,
    ));

    _setLoading(false);
  }

  /// Generate a response message (placeholder for actual implementation)
  String _generateResponse(String input) {
    // Simple echo response for demonstration
    final lowerInput = input.toLowerCase();
    
    if (lowerInput.contains('hello') || lowerInput.contains('hi')) {
      return 'Hi there! How are you doing today?';
    } else if (lowerInput.contains('how are you')) {
      return 'I\'m doing great, thank you for asking! How can I assist you?';
    } else if (lowerInput.contains('help')) {
      return 'I\'m here to help! You can:\n• Send text messages\n• Share images\n• Ask questions\n\nWhat would you like to do?';
    } else if (lowerInput.contains('bye') || lowerInput.contains('goodbye')) {
      return 'Goodbye! Have a great day!';
    } else {
      return 'You said: "$input"\n\nI received your message. This is a demo response from the Fluxor messaging system.';
    }
  }

  /// Determine message type based on text length
  MessageType _determineMessageType(String text) {
    return text.length < shortMessageThreshold
        ? MessageType.shortMessage
        : MessageType.longMessage;
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    _loadingController.add(loading);
  }

  /// Clear all messages
  Future<void> clearMessages() async {
    await _messageList.clear();
    await _messageList.clearStorage();
  }

  /// Get message count
  int get messageCount => _messageList.size();

  /// Search messages
  List<Message> searchMessages(String query) {
    return _messageList.search(query);
  }

  // IoBridgeListener implementations
  @override
  void onStringEvent(String eventId, String data) {
    switch (eventId) {
      case 'message_response':
        _setLoading(false);
        final messageType = _determineMessageType(data);
        _messageList.add(Message(
          text: data,
          isSent: false,
          messageType: messageType,
        ));
        break;
      case 'socket_message':
        final messageType = _determineMessageType(data);
        _messageList.add(Message(
          text: '[Socket] $data',
          isSent: false,
          messageType: messageType,
        ));
        break;
      case 'image_info':
        _messageList.add(Message(
          text: data,
          isSent: false,
          messageType: MessageType.image,
        ));
        break;
      default:
        final messageType = _determineMessageType(data);
        _messageList.add(Message(
          text: '[$eventId] $data',
          isSent: false,
          messageType: messageType,
        ));
    }
  }

  @override
  void onIntEvent(String eventId, int data) {
    switch (eventId) {
      case 'socket_client_count':
        _messageList.add(Message(
          text: '[Socket] Connected clients: $data',
          isSent: false,
        ));
        break;
      default:
        _messageList.add(Message(
          text: '[$eventId] Int: $data',
          isSent: false,
        ));
    }
  }

  @override
  void onByteArrayEvent(String eventId, Uint8List data) {
    switch (eventId) {
      case 'image_processed':
      case 'image_response':
        _setLoading(false);
        _messageList.add(Message(
          text: '✅ Image processing complete: ${data.length} bytes',
          isSent: false,
          messageType: MessageType.image,
        ));
        break;
      default:
        _messageList.add(Message(
          text: '[$eventId] ByteArray: ${data.length} bytes',
          isSent: false,
        ));
    }
  }

  /// Dispose resources
  void dispose() {
    _loadingController.close();
    _messageList.dispose();
  }
}
