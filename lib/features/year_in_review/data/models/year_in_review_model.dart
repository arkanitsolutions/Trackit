import 'package:isar/isar.dart';
import '../../domain/entities/year_in_review.dart';

part 'year_in_review_model.g.dart';

@collection
class YearInReviewModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int year;

  late DateTime generatedAt;

  // Overall statistics
  late int totalItemsConsumed;
  late int totalBooks;
  late int totalMovies;
  late int totalTvSeries;
  late int totalVideoGames;
  late int totalAudiobooks;

  // Books statistics
  late int totalPagesRead;
  late int averageBookLength;
  late double averageReadingSpeed;
  String? favoriteAuthor;
  late int favoriteAuthorCount;
  late List<String> topGenresKeys;
  late List<int> topGenresValues;
  String? longestBook;
  int? longestBookPages;
  String? shortestBook;
  int? shortestBookPages;

  // Movies statistics
  late int totalMovieMinutes;
  String? favoriteDirector;
  late int favoriteDirectorCount;
  late List<String> topMovieGenresKeys;
  late List<int> topMovieGenresValues;
  int? longestMovieMinutes;
  String? longestMovieTitle;

  // Audiobooks statistics
  late int totalAudiobookHours;
  String? favoriteNarrator;
  late int favoriteNarratorCount;

  // Ratings & Reviews
  late double averageRating;
  late int totalRatings;
  late int fiveStarRatings;
  String? highestRatedItem;
  String? highestRatedItemType;
  double? highestRating;

  // Streaks & Engagement
  late int longestStreak;
  late int currentStreak;
  late int totalReadingDays;
  late List<int> monthlyActivityKeys;
  late List<int> monthlyActivityValues;
  String? mostProductiveMonth;
  late int mostProductiveMonthCount;

  // Time-based insights
  late List<String> completionsByMonthKeys;
  late List<int> completionsByMonthValues;
  late int itemsInProgress;
  late int itemsPlanned;

  // Unique insights
  late List<String> uniqueAuthors;
  late List<String> uniqueDirectors;
  late List<String> uniqueNarrators;
  late int totalUniqueCreators;

  /// Convert from domain entity to model
  static YearInReviewModel fromEntity(YearInReview entity) {
    final model = YearInReviewModel()
      ..year = entity.year
      ..generatedAt = entity.generatedAt
      ..totalItemsConsumed = entity.totalItemsConsumed
      ..totalBooks = entity.totalBooks
      ..totalMovies = entity.totalMovies
      ..totalTvSeries = entity.totalTvSeries
      ..totalVideoGames = entity.totalVideoGames
      ..totalAudiobooks = entity.totalAudiobooks
      ..totalPagesRead = entity.totalPagesRead
      ..averageBookLength = entity.averageBookLength
      ..averageReadingSpeed = entity.averageReadingSpeed
      ..favoriteAuthor = entity.favoriteAuthor
      ..favoriteAuthorCount = entity.favoriteAuthorCount
      ..topGenresKeys = entity.topGenres.keys.toList()
      ..topGenresValues = entity.topGenres.values.toList()
      ..longestBook = entity.longestBook
      ..longestBookPages = entity.longestBookPages
      ..shortestBook = entity.shortestBook
      ..shortestBookPages = entity.shortestBookPages
      ..totalMovieMinutes = entity.totalMovieMinutes
      ..favoriteDirector = entity.favoriteDirector
      ..favoriteDirectorCount = entity.favoriteDirectorCount
      ..topMovieGenresKeys = entity.topMovieGenres.keys.toList()
      ..topMovieGenresValues = entity.topMovieGenres.values.toList()
      ..longestMovieMinutes = entity.longestMovieMinutes
      ..longestMovieTitle = entity.longestMovieTitle
      ..totalAudiobookHours = entity.totalAudiobookHours
      ..favoriteNarrator = entity.favoriteNarrator
      ..favoriteNarratorCount = entity.favoriteNarratorCount
      ..averageRating = entity.averageRating
      ..totalRatings = entity.totalRatings
      ..fiveStarRatings = entity.fiveStarRatings
      ..highestRatedItem = entity.highestRatedItem
      ..highestRatedItemType = entity.highestRatedItemType
      ..highestRating = entity.highestRating
      ..longestStreak = entity.longestStreak
      ..currentStreak = entity.currentStreak
      ..totalReadingDays = entity.totalReadingDays
      ..monthlyActivityKeys = entity.monthlyActivity.keys.toList()
      ..monthlyActivityValues = entity.monthlyActivity.values.toList()
      ..mostProductiveMonth = entity.mostProductiveMonth
      ..mostProductiveMonthCount = entity.mostProductiveMonthCount
      ..completionsByMonthKeys = entity.completionsByMonth.keys.toList()
      ..completionsByMonthValues = entity.completionsByMonth.values.toList()
      ..itemsInProgress = entity.itemsInProgress
      ..itemsPlanned = entity.itemsPlanned
      ..uniqueAuthors = entity.uniqueAuthors
      ..uniqueDirectors = entity.uniqueDirectors
      ..uniqueNarrators = entity.uniqueNarrators
      ..totalUniqueCreators = entity.totalUniqueCreators;

    return model;
  }

  /// Convert from model to domain entity
  YearInReview toEntity() {
    final topGenresMap = <String, int>{};
    for (int i = 0; i < topGenresKeys.length; i++) {
      topGenresMap[topGenresKeys[i]] = topGenresValues[i];
    }

    final topMovieGenresMap = <String, int>{};
    for (int i = 0; i < topMovieGenresKeys.length; i++) {
      topMovieGenresMap[topMovieGenresKeys[i]] = topMovieGenresValues[i];
    }

    final monthlyActivityMap = <int, int>{};
    for (int i = 0; i < monthlyActivityKeys.length; i++) {
      monthlyActivityMap[monthlyActivityKeys[i]] = monthlyActivityValues[i];
    }

    final completionsByMonthMap = <String, int>{};
    for (int i = 0; i < completionsByMonthKeys.length; i++) {
      completionsByMonthMap[completionsByMonthKeys[i]] = completionsByMonthValues[i];
    }

    return YearInReview(
      year: year,
      generatedAt: generatedAt,
      totalItemsConsumed: totalItemsConsumed,
      totalBooks: totalBooks,
      totalMovies: totalMovies,
      totalTvSeries: totalTvSeries,
      totalVideoGames: totalVideoGames,
      totalAudiobooks: totalAudiobooks,
      totalPagesRead: totalPagesRead,
      averageBookLength: averageBookLength,
      averageReadingSpeed: averageReadingSpeed,
      favoriteAuthor: favoriteAuthor,
      favoriteAuthorCount: favoriteAuthorCount,
      topGenres: topGenresMap,
      longestBook: longestBook,
      longestBookPages: longestBookPages,
      shortestBook: shortestBook,
      shortestBookPages: shortestBookPages,
      totalMovieMinutes: totalMovieMinutes,
      favoriteDirector: favoriteDirector,
      favoriteDirectorCount: favoriteDirectorCount,
      topMovieGenres: topMovieGenresMap,
      longestMovieMinutes: longestMovieMinutes,
      longestMovieTitle: longestMovieTitle,
      totalAudiobookHours: totalAudiobookHours,
      favoriteNarrator: favoriteNarrator,
      favoriteNarratorCount: favoriteNarratorCount,
      averageRating: averageRating,
      totalRatings: totalRatings,
      fiveStarRatings: fiveStarRatings,
      highestRatedItem: highestRatedItem,
      highestRatedItemType: highestRatedItemType,
      highestRating: highestRating,
      longestStreak: longestStreak,
      currentStreak: currentStreak,
      totalReadingDays: totalReadingDays,
      monthlyActivity: monthlyActivityMap,
      mostProductiveMonth: mostProductiveMonth,
      mostProductiveMonthCount: mostProductiveMonthCount,
      completionsByMonth: completionsByMonthMap,
      itemsInProgress: itemsInProgress,
      itemsPlanned: itemsPlanned,
      uniqueAuthors: uniqueAuthors,
      uniqueDirectors: uniqueDirectors,
      uniqueNarrators: uniqueNarrators,
      totalUniqueCreators: totalUniqueCreators,
    );
  }
}

