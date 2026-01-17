import '../../domain/models/message.dart';
import 'blob_storage.dart';

/// MessageStorage - Handles local persistence of messages using blob storage
/// Wrapper around BlobStorage to maintain compatibility with the Android implementation
class MessageStorage {
  final BlobStorage _blobStorage;

  MessageStorage({BlobStorage? blobStorage})
      : _blobStorage = blobStorage ?? BlobStorage();

  /// Save messages to local storage
  Future<void> saveMessages(List<Message> messages) async {
    await _blobStorage.saveMessages(messages);
  }

  /// Load messages from local storage
  Future<List<Message>> loadMessages() async {
    return await _blobStorage.loadMessages();
  }

  /// Clear all stored messages
  Future<void> clearMessages() async {
    await _blobStorage.clearMessages();
  }

  /// Check if messages exist in storage
  Future<bool> hasMessages() async {
    return await _blobStorage.hasMessages();
  }

  /// Get storage file size in bytes
  Future<int> getStorageSize() async {
    return await _blobStorage.getStorageSize();
  }
}
