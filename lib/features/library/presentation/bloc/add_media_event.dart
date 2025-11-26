import 'package:equatable/equatable.dart';

abstract class AddMediaEvent extends Equatable {
  const AddMediaEvent();

  @override
  List<Object?> get props => [];
}

class SearchBooksEvent extends AddMediaEvent {
  final String query;

  const SearchBooksEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchMoviesEvent extends AddMediaEvent {
  final String query;

  const SearchMoviesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchTvSeriesEvent extends AddMediaEvent {
  final String query;

  const SearchTvSeriesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchGamesEvent extends AddMediaEvent {
  final String query;

  const SearchGamesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class SearchBookByISBNEvent extends AddMediaEvent {
  final String isbn;

  const SearchBookByISBNEvent(this.isbn);

  @override
  List<Object?> get props => [isbn];
}

class ClearSearchEvent extends AddMediaEvent {
  const ClearSearchEvent();
}

class CreateCustomMediaEvent extends AddMediaEvent {
  final String type; // 'book', 'movie', 'audiobook', 'tv_series', 'video_game'
  final String title;
  final String? coverImagePath;
  final String? description;
  final Map<String, dynamic> customFields;

  const CreateCustomMediaEvent({
    required this.type,
    required this.title,
    this.coverImagePath,
    this.description,
    this.customFields = const {},
  });

  @override
  List<Object?> get props => [type, title, coverImagePath, description, customFields];
}

