import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';

abstract class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadLibraryEvent extends LibraryEvent {
  final String? filterType;
  final String? filterStatus;

  const LoadLibraryEvent({this.filterType, this.filterStatus});

  @override
  List<Object?> get props => [filterType, filterStatus];
}

class AddMediaItemEvent extends LibraryEvent {
  final MediaItem item;

  const AddMediaItemEvent(this.item);

  @override
  List<Object?> get props => [item];
}

class UpdateMediaItemEvent extends LibraryEvent {
  final MediaItem item;

  const UpdateMediaItemEvent(this.item);

  @override
  List<Object?> get props => [item];
}

class DeleteMediaItemEvent extends LibraryEvent {
  final String id;

  const DeleteMediaItemEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterLibraryEvent extends LibraryEvent {
  final String? type;
  final String? status;

  const FilterLibraryEvent({this.type, this.status});

  @override
  List<Object?> get props => [type, status];
}

class SearchLibraryEvent extends LibraryEvent {
  final String query;

  const SearchLibraryEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SortLibraryEvent extends LibraryEvent {
  final String sortBy; // 'title', 'dateAdded', 'rating', 'progress'
  final bool ascending;

  const SortLibraryEvent({
    required this.sortBy,
    this.ascending = true,
  });

  @override
  List<Object?> get props => [sortBy, ascending];
}

class ApplyAdvancedFiltersEvent extends LibraryEvent {
  final String? type;
  final String? status;
  final String? genre;
  final int? minYear;
  final int? maxYear;
  final double? minRating;
  final String? searchQuery;
  final String? sortBy;
  final bool sortAscending;

  const ApplyAdvancedFiltersEvent({
    this.type,
    this.status,
    this.genre,
    this.minYear,
    this.maxYear,
    this.minRating,
    this.searchQuery,
    this.sortBy,
    this.sortAscending = true,
  });

  @override
  List<Object?> get props => [
        type,
        status,
        genre,
        minYear,
        maxYear,
        minRating,
        searchQuery,
        sortBy,
        sortAscending,
      ];
}

class ClearFiltersEvent extends LibraryEvent {
  const ClearFiltersEvent();
}

