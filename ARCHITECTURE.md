# AllTracker Architecture Documentation

## Overview

AllTracker is a high-end media tracking application built with Flutter, following Clean Architecture principles and designed for future integration with Life OS.

## Architecture Principles

### 1. Clean Architecture

The application is structured in three main layers:

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (UI, BLoC, Pages, Widgets)            │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│          Domain Layer                   │
│  (Entities, Use Cases, Repositories)   │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│           Data Layer                    │
│  (Models, Data Sources, Repositories)  │
└─────────────────────────────────────────┘
```

### 2. Dependency Rule

Dependencies flow inward:
- **Presentation** depends on **Domain**
- **Data** depends on **Domain**
- **Domain** depends on nothing (pure business logic)

### 3. Modular Design

Each feature is self-contained and can be extracted as a standalone module:

```
features/
├── library/        # Core tracking feature
├── reader/         # EPUB reader module
└── player/         # Audio player module
```

## Layer Details

### Presentation Layer

**Responsibilities:**
- Display UI
- Handle user interactions
- Manage UI state with BLoC

**Components:**
- **Pages**: Full-screen views
- **Widgets**: Reusable UI components
- **BLoC**: State management (Events, States, Bloc)

**Example:**
```dart
@injectable
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final GetLibraryUseCase _getLibraryUseCase;
  
  LibraryBloc(this._getLibraryUseCase) : super(LibraryInitial()) {
    on<LoadLibraryEvent>(_onLoadLibrary);
  }
}
```

### Domain Layer

**Responsibilities:**
- Define business entities
- Implement business logic
- Define repository contracts

**Components:**
- **Entities**: Pure business objects (Book, Movie, AudioBook)
- **Use Cases**: Single-responsibility business operations
- **Repository Interfaces**: Abstract data access

**Example:**
```dart
@injectable
class GetLibraryUseCase {
  final IMediaRepository _repository;
  
  GetLibraryUseCase(this._repository);
  
  Future<Either<Failure, List<MediaItem>>> call({String? type}) {
    if (type != null) {
      return _repository.getItemsByType(type);
    }
    return _repository.getAllItems();
  }
}
```

### Data Layer

**Responsibilities:**
- Implement repository interfaces
- Manage data sources (local & remote)
- Handle data transformation

**Components:**
- **Models**: Data transfer objects with serialization
- **Data Sources**: Local (Isar) and Remote (API)
- **Repository Implementations**: Offline-first strategy

**Example:**
```dart
@LazySingleton(as: IMediaRepository)
class MediaRepositoryImpl implements IMediaRepository {
  final LocalDataSource _localDataSource;
  final RemoteDataSource _remoteDataSource;
  
  @override
  Future<Either<Failure, List<MediaItem>>> getAllItems() async {
    try {
      final models = await _localDataSource.getAllItems();
      return Right(models.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
```

## Key Patterns

### 1. BLoC Pattern

**State Management Flow:**
```
User Action → Event → BLoC → Use Case → Repository → State → UI Update
```

**Benefits:**
- Separation of business logic from UI
- Testable state management
- Predictable state changes

### 2. Repository Pattern

**Offline-First Strategy:**
```
1. Try local cache first
2. Return cached data immediately
3. Fetch from remote in background
4. Update cache with fresh data
5. Emit updated state
```

**Benefits:**
- Works offline
- Fast initial load
- Automatic sync when online

### 3. Dependency Injection

**Using GetIt + Injectable:**
```dart
@injectable
class MyService {
  final MyDependency dependency;
  MyService(this.dependency);
}

// Auto-generated registration
configureDependencies();
final service = getIt<MyService>();
```

**Benefits:**
- Loose coupling
- Easy testing with mocks
- Centralized configuration

### 4. Use Case Pattern

**Single Responsibility:**
```dart
@injectable
class AddMediaItemUseCase {
  final IMediaRepository _repository;
  
  AddMediaItemUseCase(this._repository);
  
  Future<Either<Failure, void>> call(MediaItem item) {
    return _repository.addItem(item);
  }
}
```

**Benefits:**
- Clear business operations
- Reusable logic
- Easy to test

## Feature Modules

### Library Module (Core)

**Purpose**: Track movies, books, and audiobooks

**Structure:**
```
library/
├── data/
│   ├── datasources/
│   │   ├── local_data_source.dart      # Isar database
│   │   └── remote_data_source.dart     # API calls
│   ├── models/
│   │   ├── media_item_model.dart       # Isar schema
│   │   ├── google_books_dto.dart       # API response
│   │   └── tmdb_movie_dto.dart         # API response
│   └── repositories/
│       └── media_repository_impl.dart   # Implementation
├── domain/
│   ├── entities/
│   │   ├── media_item.dart             # Base entity
│   │   ├── book.dart                   # Book entity
│   │   ├── movie.dart                  # Movie entity
│   │   └── audiobook.dart              # AudioBook entity
│   ├── repositories/
│   │   └── i_media_repository.dart     # Interface
│   └── usecases/
│       ├── get_library_usecase.dart
│       ├── add_media_item_usecase.dart
│       ├── update_progress_usecase.dart
│       └── ...
└── presentation/
    ├── bloc/
    │   ├── library_bloc.dart
    │   ├── media_details_bloc.dart
    │   └── add_media_bloc.dart
    ├── pages/
    │   ├── library_page.dart
    │   ├── media_details_page.dart
    │   └── add_media_page.dart
    └── widgets/
        └── media_card.dart
```

### Reader Module (Feature)

**Purpose**: Read EPUB books with progress tracking

**Integration:**
- Uses `UpdateProgressUseCase` from Library module
- Isolated BLoC for reader-specific state
- Bridge pattern for progress saving

**Structure:**
```
reader/
├── presentation/
│   ├── bloc/
│   │   ├── reader_bloc.dart
│   │   ├── reader_event.dart
│   │   └── reader_state.dart
│   ├── pages/
│   │   └── reader_page.dart
│   └── widgets/
│       └── reader_controls.dart
```

### Player Module (Service)

**Purpose**: Play audiobooks with background support

**Integration:**
- Background service with `audio_service`
- Progress tracking via `UpdateProgressUseCase`
- Platform-agnostic audio playback

**Structure:**
```
player/
├── data/
│   └── audio_handler.dart              # Background service
└── presentation/
    ├── bloc/
    │   ├── player_bloc.dart
    │   ├── player_event.dart
    │   └── player_state.dart
    └── pages/
        └── audio_player_page.dart
```

## Service Modules

### Haptic Service

**Purpose**: Premium haptic feedback

**Implementation:**
- Abstract interface: `IHapticService`
- Platform channels for native code
- iOS: CHHapticEngine (120Hz)
- Android: VibrationEffect
- Automatic fallback to basic vibration

**Usage:**
```dart
@injectable
class MyBloc {
  final IHapticService _hapticService;
  
  void onAction() {
    _hapticService.success();
  }
}
```

## Data Flow

### Read Operation (Offline-First)

```
1. User opens Library Page
2. LibraryBloc emits LoadLibraryEvent
3. GetLibraryUseCase called
4. MediaRepository queries LocalDataSource
5. Isar returns cached data
6. Repository converts models to entities
7. Use case returns Either<Failure, List<MediaItem>>
8. BLoC emits LibraryLoaded state
9. UI updates with data
```

### Write Operation

```
1. User adds media item
2. LibraryBloc emits AddMediaItemEvent
3. AddMediaItemUseCase called
4. MediaRepository saves to LocalDataSource
5. Isar persists data
6. Repository returns success
7. BLoC reloads library
8. UI updates
```

### Search Operation (Remote)

```
1. User searches for book
2. AddMediaBloc emits SearchBooksEvent
3. SearchMediaUseCase called
4. MediaRepository calls RemoteDataSource
5. Dio makes API request to Google Books
6. Response converted to DTOs
7. DTOs converted to entities
8. BLoC emits SearchResults state
9. UI displays results
```

## Testing Strategy

### Unit Tests

**Test Use Cases:**
```dart
test('should get all media items from repository', () async {
  // arrange
  when(mockRepository.getAllItems())
      .thenAnswer((_) async => Right(tMediaList));
  
  // act
  final result = await useCase();
  
  // assert
  expect(result, Right(tMediaList));
  verify(mockRepository.getAllItems());
});
```

### BLoC Tests

**Test State Transitions:**
```dart
blocTest<LibraryBloc, LibraryState>(
  'should emit [Loading, Loaded] when successful',
  build: () => bloc,
  act: (bloc) => bloc.add(LoadLibraryEvent()),
  expect: () => [LibraryLoading(), LibraryLoaded(items: tMediaList)],
);
```

### Widget Tests

**Test UI Components:**
```dart
testWidgets('should display book title', (tester) async {
  await tester.pumpWidget(MediaCard(item: testBook));
  expect(find.text('Test Book'), findsOneWidget);
});
```

### Integration Tests

**Test Full Flows:**
```dart
testWidgets('should navigate to add media page', (tester) async {
  app.main();
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.add));
  expect(find.text('Add Media'), findsOneWidget);
});
```

## Life OS Integration

### Compatibility

AllTracker is designed to be merged with Life OS:

1. **Same Architecture**: Clean Architecture with BLoC
2. **Same DI**: GetIt + Injectable
3. **Same Routing**: Go Router
4. **Same Database**: Isar
5. **Same Patterns**: Repository, Use Case, BLoC

### Integration Steps (Future)

1. Move `features/library` to Life OS features
2. Register dependencies in Life OS DI
3. Add routes to Life OS router
4. Merge theme with Life OS design system
5. Share common services (haptic, etc.)

## Performance Considerations

### Database

- **Isar**: Fast NoSQL database
- **Indexes**: On frequently queried fields
- **Lazy Loading**: Load details on demand

### Images

- **Cached Network Image**: Automatic caching
- **Placeholder**: Show while loading
- **Error Handling**: Fallback to icon

### State Management

- **BLoC**: Efficient state updates
- **Equatable**: Prevent unnecessary rebuilds
- **Stream Subscriptions**: Properly disposed

### Background Services

- **Audio Service**: Efficient background playback
- **Progress Tracking**: Debounced saves
- **Lifecycle Management**: Proper cleanup

## Security

### API Keys

- Store in `constants.dart`
- Add to `.gitignore` for production
- Use environment variables in CI/CD

### Data Privacy

- All data stored locally
- No analytics or tracking
- User controls all data

## Future Enhancements

### Planned Features

1. **Cloud Sync**: Google Drive integration
2. **Social**: Share recommendations
3. **Analytics**: Reading statistics
4. **Collections**: Custom grouping
5. **Import/Export**: Backup functionality

### Scalability

- Modular architecture supports easy feature addition
- Clean separation allows parallel development
- Testable design ensures quality at scale

---

**This architecture ensures AllTracker is maintainable, testable, and ready for Life OS integration.**

