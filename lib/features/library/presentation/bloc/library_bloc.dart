import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/usecases/add_media_item_usecase.dart';
import '../../domain/usecases/delete_media_item_usecase.dart';
import '../../domain/usecases/get_library_usecase.dart';
import 'library_event.dart';
import 'library_state.dart';

@injectable
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final GetLibraryUseCase _getLibraryUseCase;
  final AddMediaItemUseCase _addMediaItemUseCase;
  final DeleteMediaItemUseCase _deleteMediaItemUseCase;

  LibraryBloc(
    this._getLibraryUseCase,
    this._addMediaItemUseCase,
    this._deleteMediaItemUseCase,
  ) : super(LibraryInitial()) {
    on<LoadLibraryEvent>(_onLoadLibrary);
    on<AddMediaItemEvent>(_onAddMediaItem);
    on<UpdateMediaItemEvent>(_onUpdateMediaItem);
    on<DeleteMediaItemEvent>(_onDeleteMediaItem);
    on<FilterLibraryEvent>(_onFilterLibrary);
    on<SearchLibraryEvent>(_onSearchLibrary);
    on<SortLibraryEvent>(_onSortLibrary);
    on<ApplyAdvancedFiltersEvent>(_onApplyAdvancedFilters);
    on<ClearFiltersEvent>(_onClearFilters);
  }

  Future<void> _onLoadLibrary(
    LoadLibraryEvent event,
    Emitter<LibraryState> emit,
  ) async {
    emit(LibraryLoading());

    final result = await _getLibraryUseCase(
      type: event.filterType,
      status: event.filterStatus,
    );

    result.fold(
      (failure) => emit(LibraryError(failure.message)),
      (items) => emit(LibraryLoaded(
        items: items,
        filterType: event.filterType,
        filterStatus: event.filterStatus,
      )),
    );
  }

  Future<void> _onAddMediaItem(
    AddMediaItemEvent event,
    Emitter<LibraryState> emit,
  ) async {
    final result = await _addMediaItemUseCase(event.item);

    result.fold(
      (failure) => emit(LibraryError(failure.message)),
      (_) {
        // Reload library after adding
        add(LoadLibraryEvent(
          filterType: state is LibraryLoaded
              ? (state as LibraryLoaded).filterType
              : null,
          filterStatus: state is LibraryLoaded
              ? (state as LibraryLoaded).filterStatus
              : null,
        ));
      },
    );
  }

  Future<void> _onUpdateMediaItem(
    UpdateMediaItemEvent event,
    Emitter<LibraryState> emit,
  ) async {
    final result = await _addMediaItemUseCase(event.item);

    result.fold(
      (failure) => emit(LibraryError(failure.message)),
      (_) {
        // Reload library after updating
        add(LoadLibraryEvent(
          filterType: state is LibraryLoaded
              ? (state as LibraryLoaded).filterType
              : null,
          filterStatus: state is LibraryLoaded
              ? (state as LibraryLoaded).filterStatus
              : null,
        ));
      },
    );
  }

  Future<void> _onDeleteMediaItem(
    DeleteMediaItemEvent event,
    Emitter<LibraryState> emit,
  ) async {
    final result = await _deleteMediaItemUseCase(event.id);

    result.fold(
      (failure) => emit(LibraryError(failure.message)),
      (_) {
        // Reload library after deleting
        add(LoadLibraryEvent(
          filterType: state is LibraryLoaded
              ? (state as LibraryLoaded).filterType
              : null,
          filterStatus: state is LibraryLoaded
              ? (state as LibraryLoaded).filterStatus
              : null,
        ));
      },
    );
  }

  Future<void> _onFilterLibrary(
    FilterLibraryEvent event,
    Emitter<LibraryState> emit,
  ) async {
    add(LoadLibraryEvent(
      filterType: event.type,
      filterStatus: event.status,
    ));
  }

  Future<void> _onSearchLibrary(
    SearchLibraryEvent event,
    Emitter<LibraryState> emit,
  ) async {
    if (state is! LibraryLoaded) return;

    final currentState = state as LibraryLoaded;
    final allItems = await _getAllItems();

    final filteredItems = _applySearch(allItems, event.query);

    emit(currentState.copyWith(
      items: filteredItems,
      searchQuery: event.query,
    ));
  }

  Future<void> _onSortLibrary(
    SortLibraryEvent event,
    Emitter<LibraryState> emit,
  ) async {
    if (state is! LibraryLoaded) return;

    final currentState = state as LibraryLoaded;
    final sortedItems = _applySorting(
      List.from(currentState.items),
      event.sortBy,
      event.ascending,
    );

    emit(currentState.copyWith(
      items: sortedItems,
      sortBy: event.sortBy,
      sortAscending: event.ascending,
    ));
  }

  Future<void> _onApplyAdvancedFilters(
    ApplyAdvancedFiltersEvent event,
    Emitter<LibraryState> emit,
  ) async {
    emit(LibraryLoading());

    final allItems = await _getAllItems();
    var filteredItems = List<MediaItem>.from(allItems);

    // Apply type filter
    if (event.type != null) {
      filteredItems = filteredItems.where((item) => item.type == event.type).toList();
    }

    // Apply status filter
    if (event.status != null) {
      filteredItems = filteredItems.where((item) => item.status == event.status).toList();
    }

    // Apply genre filter (using tags as a proxy for genres)
    if (event.genre != null && event.genre!.isNotEmpty) {
      filteredItems = filteredItems.where((item) {
        return item.tags.any((tag) => tag.toLowerCase().contains(event.genre!.toLowerCase()));
      }).toList();
    }

    // Year filter not supported (MediaItem doesn't have releaseYear field)
    // This would require type checking for Book/Movie/Audiobook subclasses

    // Apply rating filter
    if (event.minRating != null) {
      filteredItems = filteredItems.where((item) {
        final rating = item.rating;
        return rating != null && rating >= event.minRating!;
      }).toList();
    }

    // Apply search query
    if (event.searchQuery != null && event.searchQuery!.isNotEmpty) {
      filteredItems = _applySearch(filteredItems, event.searchQuery!);
    }

    // Apply sorting
    if (event.sortBy != null) {
      filteredItems = _applySorting(filteredItems, event.sortBy!, event.sortAscending);
    }

    emit(LibraryLoaded(
      items: filteredItems,
      filterType: event.type,
      filterStatus: event.status,
      filterGenre: event.genre,
      minYear: event.minYear,
      maxYear: event.maxYear,
      minRating: event.minRating,
      searchQuery: event.searchQuery,
      sortBy: event.sortBy,
      sortAscending: event.sortAscending,
    ));
  }

  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<LibraryState> emit,
  ) async {
    add(const LoadLibraryEvent());
  }

  Future<List<MediaItem>> _getAllItems() async {
    final result = await _getLibraryUseCase();
    return result.fold(
      (failure) => <MediaItem>[],
      (items) => items,
    );
  }

  List<MediaItem> _applySearch(List<MediaItem> items, String query) {
    final lowerQuery = query.toLowerCase();
    return items.where((item) {
      final titleMatch = item.title.toLowerCase().contains(lowerQuery);
      final descMatch = item.description?.toLowerCase().contains(lowerQuery) ?? false;
      final tagsMatch = item.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
      return titleMatch || descMatch || tagsMatch;
    }).toList();
  }

  List<MediaItem> _applySorting(List<MediaItem> items, String sortBy, bool ascending) {
    final sorted = List<MediaItem>.from(items);

    switch (sortBy) {
      case 'title':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'dateAdded':
        sorted.sort((a, b) => a.addedDate.compareTo(b.addedDate));
        break;
      case 'rating':
        sorted.sort((a, b) {
          final ratingA = a.rating ?? 0.0;
          final ratingB = b.rating ?? 0.0;
          return ratingA.compareTo(ratingB);
        });
        break;
      // Year sorting not supported (MediaItem doesn't have releaseYear field)
      default:
        break;
    }

    return ascending ? sorted : sorted.reversed.toList();
  }
}

