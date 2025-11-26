import 'media_item.dart';

class VideoGame extends MediaItem {
  final String? rawgId;
  final DateTime? releaseDate;
  final List<String> platforms;
  final List<String> genres;
  final double? rawgRating; // RAWG rating (0-5)
  final int? metacriticScore; // Metacritic score (0-100)
  final int? playtime; // Average playtime in hours
  final String? esrbRating; // E, E10+, T, M, AO, RP
  final List<String> developers;
  final List<String> publishers;
  final String? website;

  const VideoGame({
    required super.id,
    required super.title,
    super.coverUrl,
    super.description,
    required super.addedDate,
    super.lastAccessedDate,
    required super.status,
    super.rating,
    super.tags,
    this.rawgId,
    this.releaseDate,
    this.platforms = const [],
    this.genres = const [],
    this.rawgRating,
    this.metacriticScore,
    this.playtime,
    this.esrbRating,
    this.developers = const [],
    this.publishers = const [],
    this.website,
  }) : super(type: 'video_game');

  @override
  VideoGame copyWith({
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
    String? rawgId,
    DateTime? releaseDate,
    List<String>? platforms,
    List<String>? genres,
    double? rawgRating,
    int? metacriticScore,
    int? playtime,
    String? esrbRating,
    List<String>? developers,
    List<String>? publishers,
    String? website,
  }) {
    return VideoGame(
      id: id ?? this.id,
      title: title ?? this.title,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      addedDate: addedDate ?? this.addedDate,
      lastAccessedDate: lastAccessedDate ?? this.lastAccessedDate,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      rawgId: rawgId ?? this.rawgId,
      releaseDate: releaseDate ?? this.releaseDate,
      platforms: platforms ?? this.platforms,
      genres: genres ?? this.genres,
      rawgRating: rawgRating ?? this.rawgRating,
      metacriticScore: metacriticScore ?? this.metacriticScore,
      playtime: playtime ?? this.playtime,
      esrbRating: esrbRating ?? this.esrbRating,
      developers: developers ?? this.developers,
      publishers: publishers ?? this.publishers,
      website: website ?? this.website,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        rawgId,
        releaseDate,
        platforms,
        genres,
        rawgRating,
        metacriticScore,
        playtime,
        esrbRating,
        developers,
        publishers,
        website,
      ];
}

