import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/movie.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/constants.dart';

part 'tmdb_movie_dto.g.dart';

@JsonSerializable()
class TmdbMovieSearchResponse {
  final List<TmdbMovieDto>? results;

  TmdbMovieSearchResponse({this.results});

  factory TmdbMovieSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieSearchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbMovieSearchResponseToJson(this);
}

@JsonSerializable()
class TmdbMovieDto {
  final int? id;
  final String? title;
  final String? overview;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'release_date')
  final String? releaseDate;
  @JsonKey(name: 'vote_average')
  final double? voteAverage;
  @JsonKey(name: 'genre_ids')
  final List<int>? genreIds;

  TmdbMovieDto({
    this.id,
    this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.genreIds,
  });

  factory TmdbMovieDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbMovieDtoToJson(this);

  Movie toEntity() {
    const uuid = Uuid();
    return Movie(
      id: uuid.v4(),
      title: title ?? 'Unknown Title',
      coverUrl: posterPath != null
          ? '${AppConstants.tmdbImageBaseUrl}$posterPath'
          : null,
      backdropUrl: backdropPath != null
          ? '${AppConstants.tmdbImageBaseUrl}$backdropPath'
          : null,
      description: overview,
      addedDate: DateTime.now(),
      status: 'todo',
      tmdbId: id?.toString(),
      releaseYear: releaseDate != null
          ? DateTime.tryParse(releaseDate!)?.year
          : null,
      tmdbRating: voteAverage,
    );
  }
}

@JsonSerializable()
class TmdbMovieDetailsDto {
  final int? id;
  final String? title;
  final String? overview;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'release_date')
  final String? releaseDate;
  @JsonKey(name: 'vote_average')
  final double? voteAverage;
  final List<Genre>? genres;
  final int? runtime;
  final Credits? credits;

  TmdbMovieDetailsDto({
    this.id,
    this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.genres,
    this.runtime,
    this.credits,
  });

  factory TmdbMovieDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDetailsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TmdbMovieDetailsDtoToJson(this);

  Movie toEntity() {
    const uuid = Uuid();
    return Movie(
      id: uuid.v4(),
      title: title ?? 'Unknown Title',
      coverUrl: posterPath != null
          ? '${AppConstants.tmdbImageBaseUrl}$posterPath'
          : null,
      backdropUrl: backdropPath != null
          ? '${AppConstants.tmdbImageBaseUrl}$backdropPath'
          : null,
      description: overview,
      addedDate: DateTime.now(),
      status: 'todo',
      tmdbId: id?.toString(),
      releaseYear: releaseDate != null
          ? DateTime.tryParse(releaseDate!)?.year
          : null,
      tmdbRating: voteAverage,
      runtime: runtime,
      genres: genres?.map((g) => g.name ?? '').toList() ?? [],
      cast: credits?.cast?.take(5).map((c) => c.name ?? '').toList() ?? [],
      director: credits?.crew
          ?.firstWhere(
            (c) => c.job == 'Director',
            orElse: () => CrewMember(),
          )
          .name,
    );
  }
}

@JsonSerializable()
class Genre {
  final int? id;
  final String? name;

  Genre({this.id, this.name});

  factory Genre.fromJson(Map<String, dynamic> json) => _$GenreFromJson(json);

  Map<String, dynamic> toJson() => _$GenreToJson(this);
}

@JsonSerializable()
class Credits {
  final List<CastMember>? cast;
  final List<CrewMember>? crew;

  Credits({this.cast, this.crew});

  factory Credits.fromJson(Map<String, dynamic> json) =>
      _$CreditsFromJson(json);

  Map<String, dynamic> toJson() => _$CreditsToJson(this);
}

@JsonSerializable()
class CastMember {
  final String? name;
  final String? character;

  CastMember({this.name, this.character});

  factory CastMember.fromJson(Map<String, dynamic> json) =>
      _$CastMemberFromJson(json);

  Map<String, dynamic> toJson() => _$CastMemberToJson(this);
}

@JsonSerializable()
class CrewMember {
  final String? name;
  final String? job;

  CrewMember({this.name, this.job});

  factory CrewMember.fromJson(Map<String, dynamic> json) =>
      _$CrewMemberFromJson(json);

  Map<String, dynamic> toJson() => _$CrewMemberToJson(this);
}

