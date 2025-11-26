import 'package:equatable/equatable.dart';

/// Entity representing a user's Year in Review statistics
class YearInReview extends Equatable {
  final int year;
  final DateTime generatedAt;
  
  // Overall statistics
  final int totalItemsConsumed;
  final int totalBooks;
  final int totalMovies;
  final int totalTvSeries;
  final int totalVideoGames;
  final int totalAudiobooks;
  
  // Books statistics
  final int totalPagesRead;
  final int averageBookLength;
  final double averageReadingSpeed; // pages per hour
  final String? favoriteAuthor;
  final int favoriteAuthorCount;
  final Map<String, int> topGenres; // genre -> count
  final String? longestBook;
  final int? longestBookPages;
  final String? shortestBook;
  final int? shortestBookPages;
  
  // Movies statistics
  final int totalMovieMinutes;
  final String? favoriteDirector;
  final int favoriteDirectorCount;
  final Map<String, int> topMovieGenres;
  final int? longestMovieMinutes;
  final String? longestMovieTitle;
  
  // Audiobooks statistics
  final int totalAudiobookHours;
  final String? favoriteNarrator;
  final int favoriteNarratorCount;
  
  // Ratings & Reviews
  final double averageRating;
  final int totalRatings;
  final int fiveStarRatings;
  final String? highestRatedItem;
  final String? highestRatedItemType;
  final double? highestRating;
  
  // Streaks & Engagement
  final int longestStreak;
  final int currentStreak;
  final int totalReadingDays;
  final Map<int, int> monthlyActivity; // month (1-12) -> items completed
  final String? mostProductiveMonth;
  final int mostProductiveMonthCount;
  
  // Time-based insights
  final Map<String, int> completionsByMonth; // "YYYY-MM" -> count
  final int itemsInProgress;
  final int itemsPlanned;
  
  // Unique insights
  final List<String> uniqueAuthors;
  final List<String> uniqueDirectors;
  final List<String> uniqueNarrators;
  final int totalUniqueCreators;

  const YearInReview({
    required this.year,
    required this.generatedAt,
    required this.totalItemsConsumed,
    required this.totalBooks,
    required this.totalMovies,
    required this.totalTvSeries,
    required this.totalVideoGames,
    required this.totalAudiobooks,
    required this.totalPagesRead,
    required this.averageBookLength,
    required this.averageReadingSpeed,
    this.favoriteAuthor,
    required this.favoriteAuthorCount,
    required this.topGenres,
    this.longestBook,
    this.longestBookPages,
    this.shortestBook,
    this.shortestBookPages,
    required this.totalMovieMinutes,
    this.favoriteDirector,
    required this.favoriteDirectorCount,
    required this.topMovieGenres,
    this.longestMovieMinutes,
    this.longestMovieTitle,
    required this.totalAudiobookHours,
    this.favoriteNarrator,
    required this.favoriteNarratorCount,
    required this.averageRating,
    required this.totalRatings,
    required this.fiveStarRatings,
    this.highestRatedItem,
    this.highestRatedItemType,
    this.highestRating,
    required this.longestStreak,
    required this.currentStreak,
    required this.totalReadingDays,
    required this.monthlyActivity,
    this.mostProductiveMonth,
    required this.mostProductiveMonthCount,
    required this.completionsByMonth,
    required this.itemsInProgress,
    required this.itemsPlanned,
    required this.uniqueAuthors,
    required this.uniqueDirectors,
    required this.uniqueNarrators,
    required this.totalUniqueCreators,
  });

  @override
  List<Object?> get props => [
        year,
        generatedAt,
        totalItemsConsumed,
        totalBooks,
        totalMovies,
        totalTvSeries,
        totalVideoGames,
        totalAudiobooks,
        totalPagesRead,
        averageBookLength,
        averageReadingSpeed,
        favoriteAuthor,
        favoriteAuthorCount,
        topGenres,
        longestBook,
        longestBookPages,
        shortestBook,
        shortestBookPages,
        totalMovieMinutes,
        favoriteDirector,
        favoriteDirectorCount,
        topMovieGenres,
        longestMovieMinutes,
        longestMovieTitle,
        totalAudiobookHours,
        favoriteNarrator,
        favoriteNarratorCount,
        averageRating,
        totalRatings,
        fiveStarRatings,
        highestRatedItem,
        highestRatedItemType,
        highestRating,
        longestStreak,
        currentStreak,
        totalReadingDays,
        monthlyActivity,
        mostProductiveMonth,
        mostProductiveMonthCount,
        completionsByMonth,
        itemsInProgress,
        itemsPlanned,
        uniqueAuthors,
        uniqueDirectors,
        uniqueNarrators,
        totalUniqueCreators,
      ];

  /// Get the most consumed media type
  String get mostConsumedMediaType {
    final counts = {
      'Books': totalBooks,
      'Movies': totalMovies,
      'TV Series': totalTvSeries,
      'Video Games': totalVideoGames,
      'Audiobooks': totalAudiobooks,
    };
    
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.first.key;
  }

  /// Get total hours spent (estimated)
  double get totalHoursSpent {
    // Estimate: 1 page = 2 minutes, 1 movie minute = 1 minute, 1 audiobook hour = 1 hour
    final bookHours = (totalPagesRead * 2) / 60;
    final movieHours = totalMovieMinutes / 60;
    final audiobookHours = totalAudiobookHours.toDouble();
    
    return bookHours + movieHours + audiobookHours;
  }

  /// Check if this was a productive year
  bool get wasProductiveYear => totalItemsConsumed >= 50;

  /// Get completion rate percentage
  double get completionRate {
    final total = totalItemsConsumed + itemsInProgress + itemsPlanned;
    if (total == 0) return 0.0;
    return (totalItemsConsumed / total) * 100;
  }
}

