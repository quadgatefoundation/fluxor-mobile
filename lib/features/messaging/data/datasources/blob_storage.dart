import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/models/message.dart';
import '../../domain/models/message_type.dart';

/// BlobStorage - Handles local persistence of messages using binary file storage
/// Compatible with Android/Kotlin and Swift implementations using the same binary format
class BlobStorage {
  static const String _storageDir = 'messages';
  static const String _messagesFile = 'messages.blob';

  Directory? _baseDirectory;
  File? _messagesFileRef;

  /// Initialize BlobStorage
  BlobStorage();

  /// Get or create the base directory for storage
  Future<Directory> _getBaseDirectory() async {
    if (_baseDirectory != null) return _baseDirectory!;
    
    final appDocDir = await getApplicationDocumentsDirectory();
    _baseDirectory = appDocDir;
    return _baseDirectory!;
  }

  /// Get the messages file reference
  Future<File> _getMessagesFile() async {
    if (_messagesFileRef != null) return _messagesFileRef!;

    final baseDir = await _getBaseDirectory();
    final messagesDir = Directory('${baseDir.path}/$_storageDir');

    // Ensure directory exists
    if (!await messagesDir.exists()) {
      await messagesDir.create(recursive: true);
    }

    _messagesFileRef = File('${messagesDir.path}/$_messagesFile');
    return _messagesFileRef!;
  }

  /// Serialize messages to byte array using binary format compatible with Android/Kotlin
  /// Format:
  /// - 4 bytes: message count (Int32, little-endian)
  /// - For each message:
  ///   - 4 bytes: text length (Int32, little-endian)
  ///   - N bytes: text (UTF-8)
  ///   - 1 byte: isSent (0 or 1)
  ///   - 1 byte: messageType ordinal
  ///   - 8 bytes: timestamp (Int64, little-endian)
  Uint8List _serializeMessages(List<Message> messages) {
    final buffer = BytesBuilder();

    // Write message count (4 bytes, little-endian)
    final countBytes = Uint8List(4);
    final countData = ByteData.view(countBytes.buffer);
    countData.setInt32(0, messages.length, Endian.little);
    buffer.add(countBytes);

    // Write each message
    for (final message in messages) {
      // Write text length and text bytes (UTF-8)
      final textBytes = Uint8List.fromList(message.text.codeUnits);
      final textLengthBytes = Uint8List(4);
      final textLengthData = ByteData.view(textLengthBytes.buffer);
      textLengthData.setInt32(0, textBytes.length, Endian.little);
      buffer.add(textLengthBytes);
      buffer.add(textBytes);

      // Write isSent (1 byte: 0 = false, 1 = true)
      buffer.addByte(message.isSent ? 1 : 0);

      // Write messageType (1 byte: enum ordinal)
      buffer.addByte(message.messageType.value);

      // Write timestamp (8 bytes, little-endian)
      final timestampBytes = Uint8List(8);
      final timestampData = ByteData.view(timestampBytes.buffer);
      timestampData.setInt64(0, message.timestamp, Endian.little);
      buffer.add(timestampBytes);
    }

    return buffer.toBytes();
  }

  /// Deserialize messages from byte array using binary format compatible with Android/Kotlin
  List<Message> _deserializeMessages(Uint8List data) {
    if (data.isEmpty) return [];

    try {
      final messages = <Message>[];
      int offset = 0;
      final byteData = ByteData.view(data.buffer);

      // Read message count (4 bytes, little-endian)
      if (offset + 4 > data.length) {
        throw BlobStorageException('Cannot read message count');
      }
      final count = byteData.getInt32(offset, Endian.little);
      offset += 4;

      // Read each message
      for (int i = 0; i < count; i++) {
        // Read text length (4 bytes, little-endian)
        if (offset + 4 > data.length) {
          throw BlobStorageException('Cannot read text length');
        }
        final textLength = byteData.getInt32(offset, Endian.little);
        offset += 4;

        // Read text bytes (UTF-8)
        if (offset + textLength > data.length) {
          throw BlobStorageException('Cannot read text data');
        }
        final textBytes = data.sublist(offset, offset + textLength);
        final text = String.fromCharCodes(textBytes);
        offset += textLength;

        // Read isSent (1 byte)
        if (offset >= data.length) {
          throw BlobStorageException('Cannot read isSent');
        }
        final isSent = data[offset] == 1;
        offset += 1;

        // Read messageType (1 byte)
        if (offset >= data.length) {
          throw BlobStorageException('Cannot read messageType');
        }
        final messageTypeValue = data[offset];
        final messageType = MessageType.fromValue(messageTypeValue);
        offset += 1;

        // Read timestamp (8 bytes, little-endian)
        if (offset + 8 > data.length) {
          throw BlobStorageException('Cannot read timestamp');
        }
        final timestamp = byteData.getInt64(offset, Endian.little);
        offset += 8;

        messages.add(Message(
          text: text,
          isSent: isSent,
          messageType: messageType,
          timestamp: timestamp,
        ));
      }

      return messages;
    } catch (e) {
      debugPrint('Error deserializing messages: $e');
      return [];
    }
  }

  /// Save messages to blob storage
  Future<bool> saveMessages(List<Message> messages) async {
    try {
      final file = await _getMessagesFile();
      final data = _serializeMessages(messages);
      await file.writeAsBytes(data, flush: true);
      return true;
    } catch (e) {
      debugPrint('Failed to save messages to native storage: $e');
      return false;
    }
  }

  /// Load messages from blob storage
  Future<List<Message>> loadMessages() async {
    try {
      final file = await _getMessagesFile();

      if (!await file.exists()) {
        return [];
      }

      final data = await file.readAsBytes();
      if (data.isEmpty) {
        return [];
      }

      final messages = _deserializeMessages(data);
      if (messages.isEmpty && data.isNotEmpty) {
        // Deserialization failed, clear corrupted file
        await clearMessages();
        return [];
      }

      return messages;
    } catch (e) {
      debugPrint('Error loading messages: $e');
      // If reading fails, clear corrupted file and return empty list
      await clearMessages();
      return [];
    }
  }

  /// Clear all stored messages
  Future<bool> clearMessages() async {
    try {
      final file = await _getMessagesFile();
      if (await file.exists()) {
        await file.delete();
      }
      return true;
    } catch (e) {
      debugPrint('Error clearing messages: $e');
      return false;
    }
  }

  /// Check if messages exist in storage
  Future<bool> hasMessages() async {
    try {
      final file = await _getMessagesFile();
      if (!await file.exists()) {
        return false;
      }
      final stat = await file.stat();
      return stat.size > 0;
    } catch (e) {
      return false;
    }
  }

  /// Get storage file size in bytes
  Future<int> getStorageSize() async {
    try {
      final file = await _getMessagesFile();
      if (!await file.exists()) {
        return 0;
      }
      final stat = await file.stat();
      return stat.size;
    } catch (e) {
      return 0;
    }
  }
}

/// Exception thrown when blob storage operations fail
class BlobStorageException implements Exception {
  final String message;
  BlobStorageException(this.message);

  @override
  String toString() => 'BlobStorageException: $message';
}
