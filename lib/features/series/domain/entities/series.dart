import 'package:equatable/equatable.dart';

/// Entity representing a media series (books, TV shows, movies, video games)
class Series extends Equatable {
  final String id;
  final String name;
  final String mediaType; // 'book', 'tv_series', 'movie', 'video_game'
  final String? author; // For books
  final String? creator; // For TV/Movies/Games
  final String? description;
  final int totalItems; // Total books/episodes/movies/games in series
  final List<String> mediaItemIds; // List of media IDs in order
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isCompleted;
  final String? coverImageUrl;

  // TV Series specific fields
  final int? totalSeasons;
  final int? totalEpisodes;

  // Video Game specific fields
  final String? platform; // e.g., "PlayStation", "Xbox", "PC"

  // Movie franchise specific fields
  final String? franchise; // e.g., "Marvel Cinematic Universe"

  const Series({
    required this.id,
    required this.name,
    this.mediaType = 'book', // Default to book for backward compatibility
    this.author,
    this.creator,
    this.description,
    this.totalItems = 0,
    this.mediaItemIds = const [],
    required this.createdAt,
    this.updatedAt,
    this.isCompleted = false,
    this.coverImageUrl,
    this.totalSeasons,
    this.totalEpisodes,
    this.platform,
    this.franchise,
  });

  // Backward compatibility getters
  int get totalBooks => totalItems;
  List<String> get bookIds => mediaItemIds;

  Series copyWith({
    String? id,
    String? name,
    String? mediaType,
    String? author,
    String? creator,
    String? description,
    int? totalItems,
    List<String>? mediaItemIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
    String? coverImageUrl,
    int? totalSeasons,
    int? totalEpisodes,
    String? platform,
    String? franchise,
  }) {
    return Series(
      id: id ?? this.id,
      name: name ?? this.name,
      mediaType: mediaType ?? this.mediaType,
      author: author ?? this.author,
      creator: creator ?? this.creator,
      description: description ?? this.description,
      totalItems: totalItems ?? this.totalItems,
      mediaItemIds: mediaItemIds ?? this.mediaItemIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isCompleted: isCompleted ?? this.isCompleted,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      totalSeasons: totalSeasons ?? this.totalSeasons,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      platform: platform ?? this.platform,
      franchise: franchise ?? this.franchise,
    );
  }

  int get itemsCompleted => mediaItemIds.length;
  double get progress => totalItems > 0 ? (itemsCompleted / totalItems) * 100 : 0;

  // Backward compatibility getter
  int get booksRead => itemsCompleted;

  @override
  List<Object?> get props => [
        id,
        name,
        mediaType,
        author,
        creator,
        description,
        totalItems,
        mediaItemIds,
        createdAt,
        updatedAt,
        isCompleted,
        coverImageUrl,
        totalSeasons,
        totalEpisodes,
        platform,
        franchise,
      ];
}

