# Fluxor Mobile

A Flutter mobile application with two main features:
1. **Mobile Workflow** - Manage and organize workflows
2. **Mobile Coding Agent** - AI-powered coding assistant (coming soon)

## Features

### Mobile Workflow (Primary Feature)
- Create, view, and manage workflows
- Active/Inactive workflow status
- Local persistence using SharedPreferences
- Clean Material Design 3 UI
- Stream-based reactive state management

### Mobile Coding Agent
- Placeholder for future coding agent feature

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (included with Flutter)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd fluxor-mobile
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                          # App entry point and navigation
└── features/
    ├── mobile_workflow/
    │   ├── data/
    │   │   ├── datasources/          # Local storage implementation
    │   │   └── repositories/         # Data repository layer
    │   ├── domain/
    │   │   └── models/               # Domain models
    │   └── presentation/
    │       ├── controllers/          # Business logic controllers
    │       ├── pages/                # Screen widgets
    │       └── widgets/              # Reusable UI components
    └── mobile_coding_agent/
        └── presentation/
            └── pages/                # Coding agent screens
```

## Architecture

The app follows a clean architecture pattern:
- **Presentation Layer**: UI components, controllers, and widgets
- **Domain Layer**: Business models and entities
- **Data Layer**: Repositories and data sources

## Dependencies

- `go_router`: Navigation and routing
- `provider`: State management (for future use)
- `shared_preferences`: Local data persistence

## Development

The app uses:
- Material Design 3
- Stream-based reactive programming
- Clean architecture principles
- Feature-based folder structure

## License

[Add your license here]

