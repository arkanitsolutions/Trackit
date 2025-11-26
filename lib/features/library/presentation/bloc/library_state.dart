import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';

abstract class LibraryState extends Equatable {
  const LibraryState();

  @override
  List<Object?> get props => [];
}

class LibraryInitial extends LibraryState {}

class LibraryLoading extends LibraryState {}

class LibraryLoaded extends LibraryState {
  final List<MediaItem> items;
  final String? filterType;
  final String? filterStatus;
  final String? filterGenre;
  final int? minYear;
  final int? maxYear;
  final double? minRating;
  final String? searchQuery;
  final String? sortBy;
  final bool sortAscending;

  const LibraryLoaded({
    required this.items,
    this.filterType,
    this.filterStatus,
    this.filterGenre,
    this.minYear,
    this.maxYear,
    this.minRating,
    this.searchQuery,
    this.sortBy,
    this.sortAscending = true,
  });

  LibraryLoaded copyWith({
    List<MediaItem>? items,
    String? filterType,
    String? filterStatus,
    String? filterGenre,
    int? minYear,
    int? maxYear,
    double? minRating,
    String? searchQuery,
    String? sortBy,
    bool? sortAscending,
  }) {
    return LibraryLoaded(
      items: items ?? this.items,
      filterType: filterType ?? this.filterType,
      filterStatus: filterStatus ?? this.filterStatus,
      filterGenre: filterGenre ?? this.filterGenre,
      minYear: minYear ?? this.minYear,
      maxYear: maxYear ?? this.maxYear,
      minRating: minRating ?? this.minRating,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  @override
  List<Object?> get props => [
        items,
        filterType,
        filterStatus,
        filterGenre,
        minYear,
        maxYear,
        minRating,
        searchQuery,
        sortBy,
        sortAscending,
      ];
}

class LibraryError extends LibraryState {
  final String message;

  const LibraryError(this.message);

  @override
  List<Object?> get props => [message];
}

