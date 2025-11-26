import 'media_item.dart';

class Movie extends MediaItem {
  final String? tmdbId;
  final String? director;
  final List<String> cast;
  final int? releaseYear;
  final int? runtime; // in minutes
  final List<String> genres;
  final double? tmdbRating;
  final String? trailerUrl;
  final String? backdropUrl;

  const Movie({
    required super.id,
    required super.title,
    super.coverUrl,
    super.description,
    required super.addedDate,
    super.lastAccessedDate,
    required super.status,
    super.rating,
    super.tags,
    this.tmdbId,
    this.director,
    this.cast = const [],
    this.releaseYear,
    this.runtime,
    this.genres = const [],
    this.tmdbRating,
    this.trailerUrl,
    this.backdropUrl,
  }) : super(type: 'movie');

  @override
  Movie copyWith({
    String? id,
    String? title,
    String? coverUrl,
    String? type,
    String? description,
    DateTime? addedDate,
    DateTime? lastAccessedDate,
    String? status,
    double? rating,
    List<String>? tags,
    String? tmdbId,
    String? director,
    List<String>? cast,
    int? releaseYear,
    int? runtime,
    List<String>? genres,
    double? tmdbRating,
    String? trailerUrl,
    String? backdropUrl,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      addedDate: addedDate ?? this.addedDate,
      lastAccessedDate: lastAccessedDate ?? this.lastAccessedDate,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      tmdbId: tmdbId ?? this.tmdbId,
      director: director ?? this.director,
      cast: cast ?? this.cast,
      releaseYear: releaseYear ?? this.releaseYear,
      runtime: runtime ?? this.runtime,
      genres: genres ?? this.genres,
      tmdbRating: tmdbRating ?? this.tmdbRating,
      trailerUrl: trailerUrl ?? this.trailerUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        tmdbId,
        director,
        cast,
        releaseYear,
        runtime,
        genres,
        tmdbRating,
        trailerUrl,
        backdropUrl,
      ];
}

