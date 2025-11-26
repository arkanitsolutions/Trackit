# AllTracker Project Structure

## 📁 Complete Directory Tree

```
alltracker/
│
├── android/                                    # Android native code
│   └── app/
│       └── src/
│           └── main/
│               ├── AndroidManifest.xml        # Permissions & services
│               └── kotlin/com/alltracker/
│                   └── MainActivity.kt        # Haptic feedback implementation
│
├── ios/                                       # iOS native code
│   └── Runner/
│       └── AppDelegate.swift                 # Haptic feedback implementation
│
├── lib/                                       # Main application code
│   │
│   ├── main.dart                             # App entry point
│   │
│   ├── core/                                 # Shared infrastructure
│   │   ├── di/
│   │   │   └── injection.dart               # Dependency injection setup
│   │   │
│   │   ├── error/
│   │   │   ├── exceptions.dart              # Exception types
│   │   │   └── failures.dart                # Failure types
│   │   │
│   │   ├── router/
│   │   │   └── app_router.dart              # Go Router configuration
│   │   │
│   │   ├── services/
│   │   │   ├── i_haptic_service.dart        # Haptic service interface
│   │   │   └── haptic_service_impl.dart     # Haptic implementation
│   │   │
│   │   ├── theme/
│   │   │   └── app_theme.dart               # Dark theme configuration
│   │   │
│   │   └── utils/
│   │       └── constants.dart               # API keys & constants
│   │
│   └── features/                             # Feature modules
│       │
│       ├── library/                          # Core tracking feature
│       │   │
│       │   ├── data/                         # Data layer
│       │   │   ├── datasources/
│       │   │   │   ├── local_data_source.dart      # Isar database
│       │   │   │   └── remote_data_source.dart     # API calls
│       │   │   │
│       │   │   ├── models/
│       │   │   │   ├── media_item_model.dart       # Isar schema
│       │   │   │   ├── reading_progress_model.dart # Progress schema
│       │   │   │   ├── google_books_dto.dart       # Google Books API
│       │   │   │   └── tmdb_movie_dto.dart         # TMDB API
│       │   │   │
│       │   │   └── repositories/
│       │   │       └── media_repository_impl.dart  # Repository implementation
│       │   │
│       │   ├── domain/                       # Domain layer
│       │   │   ├── entities/
│       │   │   │   ├── media_item.dart             # Base entity
│       │   │   │   ├── book.dart                   # Book entity
│       │   │   │   ├── movie.dart                  # Movie entity
│       │   │   │   ├── audiobook.dart              # AudioBook entity
│       │   │   │   └── reading_progress.dart       # Progress entity
│       │   │   │
│       │   │   ├── repositories/
│       │   │   │   └── i_media_repository.dart     # Repository interface
│       │   │   │
│       │   │   └── usecases/
│       │   │       ├── get_library_usecase.dart
│       │   │       ├── add_media_item_usecase.dart
│       │   │       ├── update_progress_usecase.dart
│       │   │       ├── get_media_details_usecase.dart
│       │   │       ├── search_media_usecase.dart
│       │   │       └── delete_media_item_usecase.dart
│       │   │
│       │   └── presentation/                 # Presentation layer
│       │       ├── bloc/
│       │       │   ├── library_bloc.dart
│       │       │   ├── library_event.dart
│       │       │   ├── library_state.dart
│       │       │   ├── media_details_bloc.dart
│       │       │   ├── media_details_event.dart
│       │       │   ├── media_details_state.dart
│       │       │   ├── add_media_bloc.dart
│       │       │   ├── add_media_event.dart
│       │       │   └── add_media_state.dart
│       │       │
│       │       ├── pages/
│       │       │   ├── library_page.dart           # Main library view
│       │       │   ├── media_details_page.dart     # Details view
│       │       │   └── add_media_page.dart         # Search & add
│       │       │
│       │       └── widgets/
│       │           └── media_card.dart             # Reusable card
│       │
│       ├── reader/                           # EPUB reader module
│       │   └── presentation/
│       │       ├── bloc/
│       │       │   ├── reader_bloc.dart
│       │       │   ├── reader_event.dart
│       │       │   └── reader_state.dart
│       │       │
│       │       ├── pages/
│       │       │   └── reader_page.dart            # EPUB reader
│       │       │
│       │       └── widgets/
│       │           └── reader_controls.dart        # Font/brightness
│       │
│       └── player/                           # Audio player module
│           ├── data/
│           │   └── audio_handler.dart              # Background service
│           │
│           └── presentation/
│               ├── bloc/
│               │   ├── player_bloc.dart
│               │   ├── player_event.dart
│               │   └── player_state.dart
│               │
│               └── pages/
│                   └── audio_player_page.dart      # Player UI
│
├── test/                                      # Unit & widget tests
│   └── features/
│       └── library/
│           ├── domain/
│           │   └── usecases/
│           │       └── get_library_usecase_test.dart
│           │
│           └── presentation/
│               ├── bloc/
│               │   └── library_bloc_test.dart
│               │
│               └── widgets/
│                   └── media_card_test.dart
│
├── integration_test/                          # Integration tests
│   └── app_test.dart
│
├── pubspec.yaml                              # Dependencies
├── analysis_options.yaml                     # Linting rules
├── build.yaml                                # Code generation config
├── .gitignore                                # Git ignore rules
│
├── README.md                                 # Project overview
├── ARCHITECTURE.md                           # Architecture guide
├── IMPLEMENTATION_SUMMARY.md                 # Implementation details
├── QUICKSTART.md                             # Quick start guide
├── setup.md                                  # Setup instructions
└── PROJECT_STRUCTURE.md                      # This file

```

## 📊 File Count by Category

### Source Code (lib/)
- **Core Infrastructure**: 8 files
- **Library Feature**: 30 files
  - Data: 7 files
  - Domain: 11 files
  - Presentation: 12 files
- **Reader Feature**: 5 files
- **Player Feature**: 5 files
- **Total Dart Files**: ~48 files

### Tests
- **Unit Tests**: 1 file
- **BLoC Tests**: 1 file
- **Widget Tests**: 1 file
- **Integration Tests**: 1 file
- **Total Test Files**: 4 files

### Native Code
- **Android**: 2 files (MainActivity.kt, AndroidManifest.xml)
- **iOS**: 1 file (AppDelegate.swift)
- **Total Native Files**: 3 files

### Documentation
- **README.md**: Project overview
- **ARCHITECTURE.md**: Architecture details
- **IMPLEMENTATION_SUMMARY.md**: Implementation summary
- **QUICKSTART.md**: Quick start guide
- **setup.md**: Setup instructions
- **PROJECT_STRUCTURE.md**: This file
- **Total Documentation**: 6 files

### Configuration
- **pubspec.yaml**: Dependencies
- **analysis_options.yaml**: Linting
- **build.yaml**: Code generation
- **.gitignore**: Version control
- **Total Config Files**: 4 files

## 🎯 Key Files Explained

### Entry Point
- **`lib/main.dart`**: App initialization, DI setup, database init, audio service init, haptic init

### Core Infrastructure
- **`lib/core/di/injection.dart`**: GetIt configuration for dependency injection
- **`lib/core/router/app_router.dart`**: Go Router with all app routes
- **`lib/core/theme/app_theme.dart`**: Dark theme with Material 3
- **`lib/core/error/failures.dart`**: Typed failures for error handling
- **`lib/core/services/i_haptic_service.dart`**: Haptic feedback interface

### Domain Layer (Business Logic)
- **`lib/features/library/domain/entities/`**: Pure business objects
- **`lib/features/library/domain/usecases/`**: Single-responsibility operations
- **`lib/features/library/domain/repositories/`**: Abstract data access

### Data Layer (Data Management)
- **`lib/features/library/data/models/`**: Isar schemas & DTOs
- **`lib/features/library/data/datasources/`**: Local (Isar) & Remote (API)
- **`lib/features/library/data/repositories/`**: Offline-first implementation

### Presentation Layer (UI)
- **`lib/features/library/presentation/bloc/`**: State management
- **`lib/features/library/presentation/pages/`**: Full-screen views
- **`lib/features/library/presentation/widgets/`**: Reusable components

### Feature Modules
- **`lib/features/reader/`**: Isolated EPUB reader
- **`lib/features/player/`**: Isolated audio player

### Native Code
- **`android/app/src/main/kotlin/com/alltracker/MainActivity.kt`**: Android haptics
- **`ios/Runner/AppDelegate.swift`**: iOS haptics with CHHapticEngine

## 🔄 Data Flow

### Read Flow
```
UI (Page)
  ↓
BLoC (Event)
  ↓
Use Case
  ↓
Repository Interface
  ↓
Repository Implementation
  ↓
Local Data Source (Isar)
  ↓
Model → Entity
  ↓
BLoC (State)
  ↓
UI (Update)
```

### Write Flow
```
UI (Action)
  ↓
BLoC (Event)
  ↓
Use Case
  ↓
Repository Interface
  ↓
Repository Implementation
  ↓
Local Data Source (Isar)
  ↓
Success/Failure
  ↓
BLoC (State)
  ↓
UI (Feedback)
```

## 🧩 Module Dependencies

### Library Module (Core)
- **Depends on**: Core infrastructure
- **Used by**: Reader, Player modules

### Reader Module
- **Depends on**: Library (UpdateProgressUseCase)
- **Independent**: Can be extracted

### Player Module
- **Depends on**: Library (UpdateProgressUseCase)
- **Independent**: Can be extracted

### Haptic Service
- **Depends on**: Nothing (core service)
- **Used by**: Reader, Player modules

## 📦 Generated Files (Not in Git)

These files are auto-generated by `build_runner`:

```
lib/
├── core/
│   └── di/
│       └── injection.config.dart              # DI configuration
│
└── features/
    └── library/
        └── data/
            └── models/
                ├── media_item_model.g.dart    # Isar schema
                ├── reading_progress_model.g.dart
                ├── google_books_dto.g.dart    # JSON serialization
                └── tmdb_movie_dto.g.dart

test/
└── features/
    └── library/
        ├── domain/
        │   └── usecases/
        │       └── get_library_usecase_test.mocks.dart
        │
        └── presentation/
            └── bloc/
                └── library_bloc_test.mocks.dart
```

## 🎨 UI Structure

### Library Page
```
Scaffold
├── AppBar (Title + Add button)
└── Column
    ├── FilterChips (Type filter)
    ├── ChoiceChips (Status filter)
    └── GridView (Media cards)
```

### Media Details Page
```
Scaffold
├── AppBar (Back + Delete)
└── SingleChildScrollView
    ├── Cover Image
    ├── Title & Metadata
    ├── Status Dropdown
    ├── Progress Indicator
    └── Action Button (Read/Play)
```

### Reader Page
```
Scaffold
└── Stack
    ├── EPUB Viewer
    ├── Top Bar (overlay)
    └── Bottom Controls (overlay)
```

### Player Page
```
Scaffold
├── AppBar
└── Column
    ├── Cover Art
    ├── Title & Author
    ├── Progress Bar
    └── Playback Controls
```

## 🔧 Configuration Files

### pubspec.yaml
- Dependencies (25+)
- Dev dependencies (9)
- Flutter configuration

### analysis_options.yaml
- Linting rules
- Code style enforcement

### build.yaml
- Code generation options
- Injectable, Isar, Retrofit config

### .gitignore
- Generated files
- Build artifacts
- IDE files
- Platform-specific files

---

**This structure ensures clean separation, modularity, and maintainability!**

