import 'dart:typed_data';

/// Interface for receiving events from the I/O Bridge.
/// Compatible with the Android/Kotlin IoBridgeListener interface
/// All callback methods should handle updates appropriately
abstract class IoBridgeListener {
  /// Called when a string event is received
  /// @param eventId Unique identifier for the event
  /// @param data String data
  void onStringEvent(String eventId, String data);

  /// Called when an integer event is received
  /// @param eventId Unique identifier for the event
  /// @param data Integer data
  void onIntEvent(String eventId, int data);

  /// Called when a float event is received
  /// @param eventId Unique identifier for the event
  /// @param data Float data
  void onFloatEvent(String eventId, double data);

  /// Called when a double event is received
  /// @param eventId Unique identifier for the event
  /// @param data Double data
  void onDoubleEvent(String eventId, double data);

  /// Called when a boolean event is received
  /// @param eventId Unique identifier for the event
  /// @param data Boolean data
  void onBooleanEvent(String eventId, bool data);

  /// Called when a byte array event is received
  /// @param eventId Unique identifier for the event
  /// @param data Byte array data
  void onByteArrayEvent(String eventId, Uint8List data);
}

/// Mixin that provides default implementations for IoBridgeListener
/// Can be used when only specific event types need to be handled
mixin IoBridgeListenerMixin implements IoBridgeListener {
  @override
  void onStringEvent(String eventId, String data) {}

  @override
  void onIntEvent(String eventId, int data) {}

  @override
  void onFloatEvent(String eventId, double data) {}

  @override
  void onDoubleEvent(String eventId, double data) {}

  @override
  void onBooleanEvent(String eventId, bool data) {}

  @override
  void onByteArrayEvent(String eventId, Uint8List data) {}
}
