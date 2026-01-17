# Fluxor Mobile

A cross-platform messaging and workflow application built with Flutter. This project is a port of [fluxor-samsui](https://github.com/quadgate/fluxor-samsui) Android/Kotlin app to support iOS, macOS, iPad, and Android.

## Features

### Messaging (New - Ported from fluxor-samsui)
- **Cross-platform compatible** - Binary storage format compatible with Android/Kotlin and Swift implementations
- **Real-time messaging UI** - Adaptive interface for iOS/macOS (Cupertino) and Android (Material)
- **Message types** - Support for short messages, long messages, images, and videos
- **Persistent storage** - Binary blob storage for efficient message persistence
- **Search functionality** - Search through message history
- **IoBridgeListener** - Interface compatible with native code communication

### Mobile Workflow
- Create, view, and manage workflows
- Active/Inactive workflow status
- Local persistence using SharedPreferences
- Clean Material Design 3 UI
- Stream-based reactive state management

### Mobile Coding Agent
- AI-powered coding assistant (coming soon)

## Supported Platforms

- **iOS** - Native Cupertino UI with tab bar navigation
- **iPadOS** - Optimized layout for larger screens
- **macOS** - Desktop layout with sidebar navigation
- **Android** - Material 3 design with bottom navigation

## Architecture

The project follows a feature-first clean architecture:

```
lib/
├── features/
│   ├── messaging/
│   │   ├── domain/
│   │   │   └── models/
│   │   │       ├── message.dart
│   │   │       ├── message_type.dart
│   │   │       └── io_bridge_listener.dart
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── blob_storage.dart
│   │   │   │   └── message_storage.dart
│   │   │   └── repositories/
│   │   │       └── message_list.dart
│   │   └── presentation/
│   │       ├── controllers/
│   │       │   └── messaging_controller.dart
│   │       ├── pages/
│   │       │   └── messaging_home_page.dart
│   │       └── widgets/
│   │           ├── message_bubble_widget.dart
│   │           ├── message_list_widget.dart
│   │           └── message_input_widget.dart
│   ├── mobile_workflow/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   └── models/
│   │   └── presentation/
│   │       ├── controllers/
│   │       ├── pages/
│   │       └── widgets/
│   └── mobile_coding_agent/
│       └── presentation/
│           └── pages/
└── main.dart
```

## Binary Storage Format

Messages are stored in a binary format compatible with the Android/Kotlin and Swift implementations:

- 4 bytes: message count (Int32, little-endian)
- For each message:
  - 4 bytes: text length (Int32, little-endian)
  - N bytes: text (UTF-8)
  - 1 byte: isSent (0 or 1)
  - 1 byte: messageType ordinal
  - 8 bytes: timestamp (Int64, little-endian)

## Getting Started

### Prerequisites

- Flutter SDK 3.0.0 or higher
- Xcode (for iOS/macOS development)
- Android Studio (for Android development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd fluxor_mobile
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
# iOS
flutter run -d ios

# macOS
flutter run -d macos

# Android
flutter run -d android

# iPad
flutter run -d ipad
```

## iOS/macOS Setup

To run on iOS or macOS, ensure you have the following minimum deployment targets:

- iOS: 12.0+
- macOS: 10.14+

## Dependencies

- `go_router`: Navigation and routing
- `provider`: State management
- `shared_preferences`: Local data persistence for workflows
- `path_provider`: File system access for blob storage
- `image_picker`: Image selection for messaging
- `cupertino_icons`: iOS-style icons

## API Compatibility

### IoBridgeListener Interface

The messaging feature implements an `IoBridgeListener` interface compatible with the native code communication pattern from the Android app:

```dart
abstract class IoBridgeListener {
  void onStringEvent(String eventId, String data);
  void onIntEvent(String eventId, int data);
  void onFloatEvent(String eventId, double data);
  void onDoubleEvent(String eventId, double data);
  void onBooleanEvent(String eventId, bool data);
  void onByteArrayEvent(String eventId, Uint8List data);
}
```

### Event Types

- `message_response`: Text message responses
- `socket_message`: Messages from socket connections
- `image_info`: Image processing information
- `image_processed`: Processed image data
- `socket_client_count`: Connected client count updates

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Credits

Based on the original [fluxor-samsui](https://github.com/quadgate/fluxor-samsui) Android project by QuadGate.
