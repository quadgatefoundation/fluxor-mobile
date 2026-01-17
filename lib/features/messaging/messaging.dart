/// Messaging Feature - Cross-platform messaging module
/// 
/// This module provides a complete messaging solution compatible with
/// Android/Kotlin and Swift implementations from the fluxor-samsui project.
/// 
/// Usage:
/// ```dart
/// import 'package:fluxor_mobile/features/messaging/messaging.dart';
/// ```

// Domain models
export 'domain/models/message.dart';
export 'domain/models/message_type.dart';
export 'domain/models/io_bridge_listener.dart';

// Data layer
export 'data/datasources/blob_storage.dart';
export 'data/datasources/message_storage.dart';
export 'data/repositories/message_list.dart';

// Presentation layer
export 'presentation/controllers/messaging_controller.dart';
export 'presentation/pages/messaging_home_page.dart';
export 'presentation/widgets/message_bubble_widget.dart';
export 'presentation/widgets/message_list_widget.dart';
export 'presentation/widgets/message_input_widget.dart';
