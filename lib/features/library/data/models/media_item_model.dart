import 'package:isar/isar.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/audiobook.dart';
import '../../domain/entities/tv_series.dart';
import '../../domain/entities/video_game.dart';
import '../../domain/entities/media_item.dart';

part 'media_item_model.g.dart';

@collection
class MediaItemModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String itemId; // UUID

  @Index()
  late String title;

  String? coverUrl;

  @Index()
  late String type; // 'movie', 'book', 'audiobook', 'tv_series', 'video_game'

  String? description;

  @Index()
  late DateTime addedDate;

  DateTime? lastAccessedDate;

  @Index()
  late String status; // 'todo', 'in_progress', 'done'

  double? rating;

  List<String> tags = [];

  // Book-specific fields
  String? author;
  String? isbn;
  int? pageCount;
  String? publisher;
  DateTime? publishedDate;
  String? language;
  List<String> categories = [];
  String? filePath;

  // Movie-specific fields
  String? tmdbId;
  String? director;
  List<String> cast = [];
  int? releaseYear;
  int? runtime;
  List<String> genres = [];
  double? tmdbRating;
  String? trailerUrl;
  String? backdropUrl;

  // AudioBook-specific fields
  String? narrator;
  int? durationSeconds;
  String? fileUrl;
  List<String> filePaths = []; // For multi-file audiobooks
  int currentChapterIndex = 0; // Current chapter/file being played

  // Progress tracking fields
  DateTime? completedDate; // When the item was marked as completed

  // TV Series specific fields
  String? creator; // TV series creator
  int? totalSeasons;
  int? totalEpisodes;
  int? currentSeason;
  int? currentEpisode;
  int? episodesWatched;

  // Video Game specific fields
  String? rawgId;
  DateTime? releaseDate;
  List<String> platforms = [];
  List<String> developers = [];
  List<String> publishers = [];
  double? rawgRating;
  int? metacriticScore;
  int? playtime;
  String? esrbRating;
  String? website;
  int? hoursPlayed; // Total hours played
  double? completionPercentage; // 0-100
  String? platform; // e.g., "PlayStation", "Xbox", "PC" (deprecated, use platforms)

  /// Convert from domain entity to model
  static MediaItemModel fromEntity(MediaItem entity) {
    final model = MediaItemModel()
      ..itemId = entity.id
      ..title = entity.title
      ..coverUrl = entity.coverUrl
      ..type = entity.type
      ..description = entity.description
      ..addedDate = entity.addedDate
      ..lastAccessedDate = entity.lastAccessedDate
      ..status = entity.status
      ..rating = entity.rating
      ..tags = entity.tags;

    if (entity is Book) {
      model
        ..author = entity.author
        ..isbn = entity.isbn
        ..pageCount = entity.pageCount
        ..publisher = entity.publisher
        ..publishedDate = entity.publishedDate
        ..language = entity.language
        ..categories = entity.categories
        ..filePath = entity.filePath;
    } else if (entity is Movie) {
      model
        ..tmdbId = entity.tmdbId
        ..director = entity.director
        ..cast = entity.cast
        ..releaseYear = entity.releaseYear
        ..runtime = entity.runtime
        ..genres = entity.genres
        ..tmdbRating = entity.tmdbRating
        ..trailerUrl = entity.trailerUrl
        ..backdropUrl = entity.backdropUrl;
    } else if (entity is AudioBook) {
      model
        ..author = entity.author
        ..narrator = entity.narrator
        ..durationSeconds = entity.durationSeconds
        ..publisher = entity.publisher
        ..publishedDate = entity.publishedDate
        ..language = entity.language
        ..categories = entity.categories
        ..filePath = entity.filePath
        ..filePaths = entity.filePaths.toList()
        ..fileUrl = entity.fileUrl
        ..currentChapterIndex = entity.currentChapterIndex;
    } else if (entity is TvSeries) {
      model
        ..tmdbId = entity.tmdbId
        ..creator = entity.creator
        ..cast = entity.cast
        ..releaseYear = entity.releaseYear
        ..genres = entity.genres
        ..tmdbRating = entity.tmdbRating
        ..trailerUrl = entity.trailerUrl
        ..backdropUrl = entity.backdropUrl
        ..totalSeasons = entity.totalSeasons
        ..totalEpisodes = entity.totalEpisodes
        ..currentSeason = entity.currentSeason
        ..currentEpisode = entity.currentEpisode;
    } else if (entity is VideoGame) {
      model
        ..rawgId = entity.rawgId
        ..releaseDate = entity.releaseDate
        ..platforms = entity.platforms
        ..genres = entity.genres
        ..rawgRating = entity.rawgRating
        ..metacriticScore = entity.metacriticScore
        ..playtime = entity.playtime
        ..esrbRating = entity.esrbRating
        ..developers = entity.developers
        ..publishers = entity.publishers
        ..website = entity.website;
    }

    return model;
  }

  /// Convert from model to domain entity
  MediaItem toEntity() {
    switch (type) {
      case 'book':
        return Book(
          id: itemId,
          title: title,
          coverUrl: coverUrl,
          description: description,
          addedDate: addedDate,
          lastAccessedDate: lastAccessedDate,
          status: status,
          rating: rating,
          tags: tags,
          author: author,
          isbn: isbn,
          pageCount: pageCount,
          publisher: publisher,
          publishedDate: publishedDate,
          language: language,
          categories: categories,
          filePath: filePath,
        );
      case 'movie':
        return Movie(
          id: itemId,
          title: title,
          coverUrl: coverUrl,
          description: description,
          addedDate: addedDate,
          lastAccessedDate: lastAccessedDate,
          status: status,
          rating: rating,
          tags: tags,
          tmdbId: tmdbId,
          director: director,
          cast: cast,
          releaseYear: releaseYear,
          runtime: runtime,
          genres: genres,
          tmdbRating: tmdbRating,
          trailerUrl: trailerUrl,
          backdropUrl: backdropUrl,
        );
      case 'audiobook':
        return AudioBook(
          id: itemId,
          title: title,
          coverUrl: coverUrl,
          description: description,
          addedDate: addedDate,
          lastAccessedDate: lastAccessedDate,
          status: status,
          rating: rating,
          tags: tags,
          author: author,
          narrator: narrator,
          durationSeconds: durationSeconds,
          publisher: publisher,
          publishedDate: publishedDate,
          language: language,
          categories: categories,
          filePath: filePath,
          filePaths: filePaths,
          fileUrl: fileUrl,
          currentChapterIndex: currentChapterIndex,
        );
      case 'tv_series':
        return TvSeries(
          id: itemId,
          title: title,
          coverUrl: coverUrl,
          description: description,
          addedDate: addedDate,
          lastAccessedDate: lastAccessedDate,
          status: status,
          rating: rating,
          tags: tags,
          tmdbId: tmdbId,
          creator: creator,
          cast: cast,
          releaseYear: releaseYear,
          genres: genres,
          tmdbRating: tmdbRating,
          trailerUrl: trailerUrl,
          backdropUrl: backdropUrl,
          totalSeasons: totalSeasons,
          totalEpisodes: totalEpisodes,
          currentSeason: currentSeason,
          currentEpisode: currentEpisode,
        );
      case 'video_game':
        return VideoGame(
          id: itemId,
          title: title,
          coverUrl: coverUrl,
          description: description,
          addedDate: addedDate,
          lastAccessedDate: lastAccessedDate,
          status: status,
          rating: rating,
          tags: tags,
          rawgId: rawgId,
          releaseDate: releaseDate,
          platforms: platforms,
          genres: genres,
          rawgRating: rawgRating,
          metacriticScore: metacriticScore,
          playtime: playtime,
          esrbRating: esrbRating,
          developers: developers,
          publishers: publishers,
          website: website,
        );
      default:
        throw Exception('Unknown media type: $type');
    }
  }
}

