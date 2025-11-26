import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../../library/data/models/media_item_model.dart';
import '../../../streaks/data/models/reading_streak_model.dart';
import '../../domain/entities/year_in_review.dart';
import '../../domain/repositories/i_year_in_review_repository.dart';
import '../models/year_in_review_model.dart';

@LazySingleton(as: IYearInReviewRepository)
class YearInReviewRepository implements IYearInReviewRepository {
  final Isar isar;

  YearInReviewRepository(this.isar);

  @override
  Future<Either<Failure, YearInReview>> generateYearInReview(int year) async {
    try {
      // Get all media items completed in the specified year
      final startOfYear = DateTime(year, 1, 1);
      final endOfYear = DateTime(year, 12, 31, 23, 59, 59);

      final allItems = await isar.mediaItemModels
          .filter()
          .addedDateBetween(startOfYear, endOfYear)
          .findAll();

      final completedItems = allItems
          .where((item) => item.status == 'done' || item.status == 'Completed')
          .toList();

      // Calculate overall statistics
      final totalItemsConsumed = completedItems.length;
      final totalBooks = completedItems.where((item) => item.type == 'book').length;
      final totalMovies = completedItems.where((item) => item.type == 'movie').length;
      final totalTvSeries = completedItems.where((item) => item.type == 'tv_series').length;
      final totalVideoGames = completedItems.where((item) => item.type == 'video_game').length;
      final totalAudiobooks = completedItems.where((item) => item.type == 'audiobook').length;

      // Calculate book statistics
      final books = completedItems.where((item) => item.type == 'book').toList();
      final totalPagesRead = books
          .where((book) => book.pageCount != null)
          .fold(0, (sum, book) => sum + book.pageCount!);

      final averageBookLength = books.isNotEmpty && totalPagesRead > 0
          ? (totalPagesRead / books.where((b) => b.pageCount != null).length).round()
          : 0;

      // Calculate reading speed (simplified: assume 30 days per book on average)
      final averageReadingSpeed = books.isNotEmpty && totalPagesRead > 0
          ? (totalPagesRead / (books.length * 30 * 24)).toDouble() // pages per hour
          : 0.0;

      // Find favorite author
      final authorCounts = <String, int>{};
      for (final book in books) {
        if (book.author != null && book.author!.isNotEmpty) {
          authorCounts[book.author!] = (authorCounts[book.author!] ?? 0) + 1;
        }
      }
      final sortedAuthors = authorCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final favoriteAuthor = sortedAuthors.isNotEmpty ? sortedAuthors.first.key : null;
      final favoriteAuthorCount = sortedAuthors.isNotEmpty ? sortedAuthors.first.value : 0;

      // Calculate top genres
      final genreCounts = <String, int>{};
      for (final book in books) {
        for (final category in book.categories) {
          genreCounts[category] = (genreCounts[category] ?? 0) + 1;
        }
      }
      final sortedGenres = genreCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topGenres = Map.fromEntries(sortedGenres.take(5));

      // Find longest and shortest books
      final booksWithPages = books.where((b) => b.pageCount != null).toList();
      booksWithPages.sort((a, b) => (b.pageCount ?? 0).compareTo(a.pageCount ?? 0));
      final longestBook = booksWithPages.isNotEmpty ? booksWithPages.first.title : null;
      final longestBookPages = booksWithPages.isNotEmpty ? booksWithPages.first.pageCount : null;
      final shortestBook = booksWithPages.isNotEmpty ? booksWithPages.last.title : null;
      final shortestBookPages = booksWithPages.isNotEmpty ? booksWithPages.last.pageCount : null;

      // Calculate movie statistics
      final movies = completedItems.where((item) => item.type == 'movie').toList();
      final totalMovieMinutes = movies
          .where((movie) => movie.runtime != null)
          .fold(0, (sum, movie) => sum + movie.runtime!);

      // Find favorite director
      final directorCounts = <String, int>{};
      for (final movie in movies) {
        if (movie.director != null && movie.director!.isNotEmpty) {
          directorCounts[movie.director!] = (directorCounts[movie.director!] ?? 0) + 1;
        }
      }
      final sortedDirectors = directorCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final favoriteDirector = sortedDirectors.isNotEmpty ? sortedDirectors.first.key : null;
      final favoriteDirectorCount = sortedDirectors.isNotEmpty ? sortedDirectors.first.value : 0;

      // Calculate top movie genres
      final movieGenreCounts = <String, int>{};
      for (final movie in movies) {
        for (final genre in movie.genres) {
          movieGenreCounts[genre] = (movieGenreCounts[genre] ?? 0) + 1;
        }
      }
      final sortedMovieGenres = movieGenreCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final topMovieGenres = Map.fromEntries(sortedMovieGenres.take(5));

      // Find longest movie
      final moviesWithRuntime = movies.where((m) => m.runtime != null).toList();
      moviesWithRuntime.sort((a, b) => (b.runtime ?? 0).compareTo(a.runtime ?? 0));
      final longestMovieMinutes = moviesWithRuntime.isNotEmpty ? moviesWithRuntime.first.runtime : null;
      final longestMovieTitle = moviesWithRuntime.isNotEmpty ? moviesWithRuntime.first.title : null;

      // Calculate audiobook statistics
      final audiobooks = completedItems.where((item) => item.type == 'audiobook').toList();
      final totalAudiobookHours = audiobooks
          .where((ab) => ab.durationSeconds != null)
          .fold(0, (sum, ab) => sum + (ab.durationSeconds! ~/ 3600));

      // Find favorite narrator
      final narratorCounts = <String, int>{};
      for (final audiobook in audiobooks) {
        if (audiobook.narrator != null && audiobook.narrator!.isNotEmpty) {
          narratorCounts[audiobook.narrator!] = (narratorCounts[audiobook.narrator!] ?? 0) + 1;
        }
      }
      final sortedNarrators = narratorCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final favoriteNarrator = sortedNarrators.isNotEmpty ? sortedNarrators.first.key : null;
      final favoriteNarratorCount = sortedNarrators.isNotEmpty ? sortedNarrators.first.value : 0;

      // Calculate ratings statistics
      final itemsWithRatings = completedItems.where((item) => item.rating != null).toList();
      final averageRating = itemsWithRatings.isNotEmpty
          ? itemsWithRatings.fold(0.0, (sum, item) => sum + item.rating!) / itemsWithRatings.length
          : 0.0;
      final totalRatings = itemsWithRatings.length;
      final fiveStarRatings = itemsWithRatings.where((item) => item.rating! >= 4.5).length;

      // Find highest rated item
      itemsWithRatings.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
      final highestRatedItem = itemsWithRatings.isNotEmpty ? itemsWithRatings.first.title : null;
      final highestRatedItemType = itemsWithRatings.isNotEmpty ? itemsWithRatings.first.type : null;
      final highestRating = itemsWithRatings.isNotEmpty ? itemsWithRatings.first.rating : null;

      // Calculate streak statistics
      final streakModel = await isar.readingStreakModels.where().findFirst();
      final longestStreak = streakModel?.longestStreak ?? 0;
      final currentStreak = streakModel?.currentStreak ?? 0;
      final totalReadingDays = streakModel?.readingDates.length ?? 0;

      // Calculate monthly activity
      final monthlyActivity = <int, int>{};
      for (int month = 1; month <= 12; month++) {
        final monthStart = DateTime(year, month, 1);
        final monthEnd = DateTime(year, month + 1, 0, 23, 59, 59);
        final count = completedItems
            .where((item) => item.addedDate.isAfter(monthStart) && item.addedDate.isBefore(monthEnd))
            .length;
        monthlyActivity[month] = count;
      }

      final sortedMonths = monthlyActivity.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final mostProductiveMonthNum = sortedMonths.isNotEmpty ? sortedMonths.first.key : 1;
      final monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June',
                          'July', 'August', 'September', 'October', 'November', 'December'];
      final mostProductiveMonth = monthNames[mostProductiveMonthNum];
      final mostProductiveMonthCount = sortedMonths.isNotEmpty ? sortedMonths.first.value : 0;

      // Calculate completions by month (for charts)
      final completionsByMonth = <String, int>{};
      for (int month = 1; month <= 12; month++) {
        final key = '$year-${month.toString().padLeft(2, '0')}';
        completionsByMonth[key] = monthlyActivity[month] ?? 0;
      }

      // Calculate items in progress and planned
      final itemsInProgress = allItems.where((item) => 
          item.status == 'in_progress' || item.status == 'In Progress').length;
      final itemsPlanned = allItems.where((item) => 
          item.status == 'todo' || item.status == 'To Watch' || 
          item.status == 'To Read' || item.status == 'To Listen').length;

      // Calculate unique creators
      final uniqueAuthors = authorCounts.keys.toList();
      final uniqueDirectors = directorCounts.keys.toList();
      final uniqueNarrators = narratorCounts.keys.toList();
      final totalUniqueCreators = uniqueAuthors.length + uniqueDirectors.length + uniqueNarrators.length;

      final yearInReview = YearInReview(
        year: year,
        generatedAt: DateTime.now(),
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
        topGenres: topGenres,
        longestBook: longestBook,
        longestBookPages: longestBookPages,
        shortestBook: shortestBook,
        shortestBookPages: shortestBookPages,
        totalMovieMinutes: totalMovieMinutes,
        favoriteDirector: favoriteDirector,
        favoriteDirectorCount: favoriteDirectorCount,
        topMovieGenres: topMovieGenres,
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
        monthlyActivity: monthlyActivity,
        mostProductiveMonth: mostProductiveMonth,
        mostProductiveMonthCount: mostProductiveMonthCount,
        completionsByMonth: completionsByMonth,
        itemsInProgress: itemsInProgress,
        itemsPlanned: itemsPlanned,
        uniqueAuthors: uniqueAuthors,
        uniqueDirectors: uniqueDirectors,
        uniqueNarrators: uniqueNarrators,
        totalUniqueCreators: totalUniqueCreators,
      );

      return Right(yearInReview);
    } catch (e) {
      return Left(CacheFailure('Failed to generate year in review: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<int>>> getAvailableYears() async {
    try {
      final allItems = await isar.mediaItemModels.where().findAll();
      
      final years = allItems
          .map((item) => item.addedDate.year)
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a)); // Sort descending

      return Right(years);
    } catch (e) {
      return Left(CacheFailure('Failed to get available years: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, YearInReview?>> getCachedYearInReview(int year) async {
    try {
      final model = await isar.yearInReviewModels
          .filter()
          .yearEqualTo(year)
          .findFirst();

      if (model == null) {
        return const Right(null);
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get cached year in review: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> cacheYearInReview(YearInReview yearInReview) async {
    try {
      final model = YearInReviewModel.fromEntity(yearInReview);
      
      await isar.writeTxn(() async {
        // Delete existing cache for this year
        final existing = await isar.yearInReviewModels
            .filter()
            .yearEqualTo(yearInReview.year)
            .findFirst();
        
        if (existing != null) {
          await isar.yearInReviewModels.delete(existing.id);
        }

        await isar.yearInReviewModels.put(model);
      });

      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to cache year in review: ${e.toString()}'));
    }
  }
}

