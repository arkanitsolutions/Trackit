import 'media_item.dart';

class TvSeries extends MediaItem {
  final String? tmdbId;
  final String? creator;
  final List<String> cast;
  final int? releaseYear;
  final List<String> genres;
  final double? tmdbRating;
  final String? trailerUrl;
  final String? backdropUrl;
  final int? totalSeasons;
  final int? totalEpisodes;
  final int? currentSeason;
  final int? currentEpisode;

  const TvSeries({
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
    this.creator,
    this.cast = const [],
    this.releaseYear,
    this.genres = const [],
    this.tmdbRating,
    this.trailerUrl,
    this.backdropUrl,
    this.totalSeasons,
    this.totalEpisodes,
    this.currentSeason,
    this.currentEpisode,
  }) : super(type: 'tv_series');

  @override
  TvSeries copyWith({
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
    String? creator,
    List<String>? cast,
    int? releaseYear,
    List<String>? genres,
    double? tmdbRating,
    String? trailerUrl,
    String? backdropUrl,
    int? totalSeasons,
    int? totalEpisodes,
    int? currentSeason,
    int? currentEpisode,
  }) {
    return TvSeries(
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
      creator: creator ?? this.creator,
      cast: cast ?? this.cast,
      releaseYear: releaseYear ?? this.releaseYear,
      genres: genres ?? this.genres,
      tmdbRating: tmdbRating ?? this.tmdbRating,
      trailerUrl: trailerUrl ?? this.trailerUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      totalSeasons: totalSeasons ?? this.totalSeasons,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      currentSeason: currentSeason ?? this.currentSeason,
      currentEpisode: currentEpisode ?? this.currentEpisode,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        tmdbId,
        creator,
        cast,
        releaseYear,
        genres,
        tmdbRating,
        trailerUrl,
        backdropUrl,
        totalSeasons,
        totalEpisodes,
        currentSeason,
        currentEpisode,
      ];
}

