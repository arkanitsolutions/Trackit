import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/video_game.dart';
import 'package:uuid/uuid.dart';

part 'rawg_game_dto.g.dart';

/// RAWG Games Search Response
/// Endpoint: https://api.rawg.io/api/games?key={api_key}&search={query}
@JsonSerializable()
class RawgGamesSearchResponse {
  @JsonKey(name: 'count')
  final int? count;
  
  @JsonKey(name: 'next')
  final String? next;
  
  @JsonKey(name: 'previous')
  final String? previous;
  
  @JsonKey(name: 'results')
  final List<RawgGameDto>? results;

  RawgGamesSearchResponse({
    this.count,
    this.next,
    this.previous,
    this.results,
  });

  factory RawgGamesSearchResponse.fromJson(Map<String, dynamic> json) =>
      _$RawgGamesSearchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RawgGamesSearchResponseToJson(this);
}

/// RAWG Game DTO
@JsonSerializable()
class RawgGameDto {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'slug')
  final String? slug;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'released')
  final String? released;
  
  @JsonKey(name: 'tba')
  final bool? tba; // To be announced
  
  @JsonKey(name: 'background_image')
  final String? backgroundImage;
  
  @JsonKey(name: 'rating')
  final double? rating;
  
  @JsonKey(name: 'rating_top')
  final int? ratingTop;
  
  @JsonKey(name: 'ratings_count')
  final int? ratingsCount;
  
  @JsonKey(name: 'metacritic')
  final int? metacritic;
  
  @JsonKey(name: 'playtime')
  final int? playtime; // Average playtime in hours
  
  @JsonKey(name: 'platforms')
  final List<RawgPlatformInfo>? platforms;
  
  @JsonKey(name: 'genres')
  final List<RawgGenre>? genres;
  
  @JsonKey(name: 'tags')
  final List<RawgTag>? tags;
  
  @JsonKey(name: 'esrb_rating')
  final RawgEsrbRating? esrbRating;
  
  @JsonKey(name: 'short_screenshots')
  final List<RawgScreenshot>? shortScreenshots;

  RawgGameDto({
    this.id,
    this.slug,
    this.name,
    this.released,
    this.tba,
    this.backgroundImage,
    this.rating,
    this.ratingTop,
    this.ratingsCount,
    this.metacritic,
    this.playtime,
    this.platforms,
    this.genres,
    this.tags,
    this.esrbRating,
    this.shortScreenshots,
  });

  factory RawgGameDto.fromJson(Map<String, dynamic> json) =>
      _$RawgGameDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RawgGameDtoToJson(this);

  /// Convert to VideoGame entity
  VideoGame toEntity() {
    const uuid = Uuid();

    return VideoGame(
      id: uuid.v4(),
      title: name ?? 'Unknown Game',
      coverUrl: backgroundImage,
      description: null, // Search results don't include description
      addedDate: DateTime.now(),
      status: 'todo',
      rawgId: id?.toString(),
      releaseDate: released != null ? DateTime.tryParse(released!) : null,
      rawgRating: rating,
      metacriticScore: metacritic,
      platforms: platforms?.map((p) => p.platform?.name ?? '').toList() ?? [],
      genres: genres?.map((g) => g.name ?? '').toList() ?? [],
      playtime: playtime,
      esrbRating: esrbRating?.name,
    );
  }
}

/// RAWG Game Details
/// Endpoint: https://api.rawg.io/api/games/{id}?key={api_key}
@JsonSerializable()
class RawgGameDetailsDto {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'slug')
  final String? slug;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'description')
  final String? description;
  
  @JsonKey(name: 'description_raw')
  final String? descriptionRaw;
  
  @JsonKey(name: 'released')
  final String? released;
  
  @JsonKey(name: 'background_image')
  final String? backgroundImage;
  
  @JsonKey(name: 'rating')
  final double? rating;
  
  @JsonKey(name: 'metacritic')
  final int? metacritic;
  
  @JsonKey(name: 'playtime')
  final int? playtime;
  
  @JsonKey(name: 'platforms')
  final List<RawgPlatformInfo>? platforms;
  
  @JsonKey(name: 'genres')
  final List<RawgGenre>? genres;
  
  @JsonKey(name: 'developers')
  final List<RawgDeveloper>? developers;
  
  @JsonKey(name: 'publishers')
  final List<RawgPublisher>? publishers;
  
  @JsonKey(name: 'esrb_rating')
  final RawgEsrbRating? esrbRating;
  
  @JsonKey(name: 'website')
  final String? website;

  RawgGameDetailsDto({
    this.id,
    this.slug,
    this.name,
    this.description,
    this.descriptionRaw,
    this.released,
    this.backgroundImage,
    this.rating,
    this.metacritic,
    this.playtime,
    this.platforms,
    this.genres,
    this.developers,
    this.publishers,
    this.esrbRating,
    this.website,
  });

  factory RawgGameDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$RawgGameDetailsDtoFromJson(json);

  Map<String, dynamic> toJson() => _$RawgGameDetailsDtoToJson(this);

  /// Convert to VideoGame entity
  VideoGame toEntity() {
    const uuid = Uuid();

    return VideoGame(
      id: uuid.v4(),
      title: name ?? 'Unknown Game',
      coverUrl: backgroundImage,
      description: descriptionRaw ?? description,
      addedDate: DateTime.now(),
      status: 'todo',
      rawgId: id?.toString(),
      releaseDate: released != null ? DateTime.tryParse(released!) : null,
      rawgRating: rating,
      metacriticScore: metacritic,
      platforms: platforms?.map((p) => p.platform?.name ?? '').toList() ?? [],
      genres: genres?.map((g) => g.name ?? '').toList() ?? [],
      playtime: playtime,
      esrbRating: esrbRating?.name,
      developers: developers?.map((d) => d.name ?? '').toList() ?? [],
      publishers: publishers?.map((p) => p.name ?? '').toList() ?? [],
      website: website,
    );
  }
}

/// Platform Info
@JsonSerializable()
class RawgPlatformInfo {
  @JsonKey(name: 'platform')
  final RawgPlatform? platform;

  RawgPlatformInfo({this.platform});

  factory RawgPlatformInfo.fromJson(Map<String, dynamic> json) =>
      _$RawgPlatformInfoFromJson(json);

  Map<String, dynamic> toJson() => _$RawgPlatformInfoToJson(this);
}

/// Platform
@JsonSerializable()
class RawgPlatform {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgPlatform({this.id, this.name, this.slug});

  factory RawgPlatform.fromJson(Map<String, dynamic> json) =>
      _$RawgPlatformFromJson(json);

  Map<String, dynamic> toJson() => _$RawgPlatformToJson(this);
}

/// Genre
@JsonSerializable()
class RawgGenre {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgGenre({this.id, this.name, this.slug});

  factory RawgGenre.fromJson(Map<String, dynamic> json) =>
      _$RawgGenreFromJson(json);

  Map<String, dynamic> toJson() => _$RawgGenreToJson(this);
}

/// Tag
@JsonSerializable()
class RawgTag {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgTag({this.id, this.name, this.slug});

  factory RawgTag.fromJson(Map<String, dynamic> json) =>
      _$RawgTagFromJson(json);

  Map<String, dynamic> toJson() => _$RawgTagToJson(this);
}

/// ESRB Rating
@JsonSerializable()
class RawgEsrbRating {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgEsrbRating({this.id, this.name, this.slug});

  factory RawgEsrbRating.fromJson(Map<String, dynamic> json) =>
      _$RawgEsrbRatingFromJson(json);

  Map<String, dynamic> toJson() => _$RawgEsrbRatingToJson(this);
}

/// Screenshot
@JsonSerializable()
class RawgScreenshot {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'image')
  final String? image;

  RawgScreenshot({this.id, this.image});

  factory RawgScreenshot.fromJson(Map<String, dynamic> json) =>
      _$RawgScreenshotFromJson(json);

  Map<String, dynamic> toJson() => _$RawgScreenshotToJson(this);
}

/// Developer
@JsonSerializable()
class RawgDeveloper {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgDeveloper({this.id, this.name, this.slug});

  factory RawgDeveloper.fromJson(Map<String, dynamic> json) =>
      _$RawgDeveloperFromJson(json);

  Map<String, dynamic> toJson() => _$RawgDeveloperToJson(this);
}

/// Publisher
@JsonSerializable()
class RawgPublisher {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'slug')
  final String? slug;

  RawgPublisher({this.id, this.name, this.slug});

  factory RawgPublisher.fromJson(Map<String, dynamic> json) =>
      _$RawgPublisherFromJson(json);

  Map<String, dynamic> toJson() => _$RawgPublisherToJson(this);
}

