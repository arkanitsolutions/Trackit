# AllTracker - High-End Media Tracker

A comprehensive Flutter application for tracking movies, books, and audiobooks with offline-first architecture and advanced features.

## 🎯 Features

### Core Tracking
- **Multi-Media Support**: Track books, movies, and audiobooks in one place
- **Status Management**: Organize media by TODO, In Progress, and Done
- **Progress Tracking**: Monitor reading/watching progress with percentage tracking
- **Offline-First**: Full functionality without internet connection
- **Cloud Sync**: Automatic synchronization with Google Drive (planned)

### Advanced Features
- **EPUB Reader**: Built-in reader with customizable font size and brightness
- **Audio Player**: Background audio playback with progress tracking
- **120Hz Haptic Feedback**: Premium haptic feedback on supported devices
- **Search & Discovery**: Search books via Google Books API and movies via TMDB API

## 🏗️ Architecture

This project follows **Clean Architecture** principles with a modular structure, designed to be compatible with the Life OS productivity system.

### Layer Structure

```
lib/
├── core/                    # Shared infrastructure
│   ├── di/                 # Dependency injection
│   ├── error/              # Error handling
│   ├── router/             # Navigation
│   ├── services/           # Platform services
│   ├── theme/              # Design system
│   └── utils/              # Constants & utilities
│
├── features/               # Feature modules
│   ├── library/           # Core tracking feature
│   │   ├── data/          # Data sources & repositories
│   │   ├── domain/        # Entities & use cases
│   │   └── presentation/  # UI & state management
│   │
│   ├── reader/            # EPUB reader module
│   └── player/            # Audio player module
```

### Key Patterns

- **Clean Architecture**: Separation of concerns across Data/Domain/Presentation layers
- **BLoC Pattern**: State management with flutter_bloc
- **Dependency Injection**: GetIt + Injectable for loose coupling
- **Repository Pattern**: Abstract data sources with offline-first strategy
- **Use Cases**: Single-responsibility business logic

## 🚀 Getting Started

### Prerequisites

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0
- Android Studio / Xcode for platform-specific development

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd alltracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🔧 Configuration

### API Keys

Update `lib/core/utils/constants.dart` with your API keys:

```dart
class ApiConstants {
  static const String googleBooksApiKey = 'YOUR_GOOGLE_BOOKS_API_KEY';
  static const String tmdbApiKey = 'YOUR_TMDB_API_KEY';
}
```

### Database

The app uses Isar for local storage. The database is automatically initialized on first launch.

## 🧪 Testing

### Run Unit Tests
```bash
flutter test
```

### Run Integration Tests
```bash
flutter test integration_test/app_test.dart
```

### Generate Test Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## 📦 Dependencies

### Core
- **flutter_bloc**: State management
- **get_it** + **injectable**: Dependency injection
- **go_router**: Navigation
- **isar**: Local database
- **dartz**: Functional programming

### Features
- **vocsy_epub_viewer**: EPUB reading
- **audio_service** + **just_audio**: Background audio
- **dio** + **retrofit**: API calls
- **cached_network_image**: Image caching

### Testing
- **bloc_test**: BLoC testing utilities
- **mockito**: Mocking framework
- **integration_test**: End-to-end testing

## 🎨 Design System

The app uses a dark theme with Material 3 design:

- **Primary Color**: Indigo (#5C6BC0)
- **Secondary Color**: Deep Purple (#7E57C2)
- **Background**: Dark (#121212)
- **Surface**: Dark Gray (#1E1E1E)

## 📱 Platform Support

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- 🚧 Web (planned)
- 🚧 Desktop (planned)

## 🔄 Offline-First Strategy

1. **Read**: Always fetch from local cache first
2. **Write**: Save to local database immediately
3. **Sync**: Background synchronization when online
4. **Conflict Resolution**: Last-write-wins strategy

## 🎯 Roadmap

### Phase 1-8 (Completed)
- ✅ Core infrastructure
- ✅ Domain & data layers
- ✅ Presentation layer
- ✅ EPUB reader
- ✅ Audio player
- ✅ Haptic feedback
- ✅ Testing framework

### Phase 9 (Completed)
- ✅ Statistics & analytics with FL Chart
- ✅ Custom collections and lists
- ✅ Import/export functionality (CSV)
- ✅ Reviews and ratings system
- ✅ Quotes and highlights
- ✅ Reading challenges
- ✅ Year in review
- ✅ Recommendations system
- ✅ Series tracking
- ✅ Multi-language support

### Future Enhancements
- 🔲 Google Drive sync
- 🔲 Social features (sharing with friends)
- 🔲 Web and desktop platforms
- 🔲 Advanced analytics and insights

## 🤝 Contributing

This project is designed to be merged with Life OS. Follow these guidelines:

1. Maintain Clean Architecture principles
2. Use BLoC for state management
3. Write tests for new features
4. Follow the existing code style
5. Document public APIs

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- **Life OS**: Architecture patterns and design principles
- **Google Books API**: Book metadata
- **TMDB API**: Movie metadata
- **Flutter Community**: Amazing packages and support

## 📞 Support

For issues and questions:
- Create an issue on GitHub
- Check existing documentation
- Review the architecture guide

---

**Built with ❤️ using Flutter and Clean Architecture**

