import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/year_in_review/domain/entities/year_in_review.dart';
import 'package:alltracker/features/year_in_review/domain/repositories/i_year_in_review_repository.dart';
import 'package:alltracker/features/year_in_review/domain/usecases/generate_year_in_review.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'generate_year_in_review_test.mocks.dart';

@GenerateMocks([IYearInReviewRepository])
void main() {
  late GenerateYearInReview usecase;
  late MockIYearInReviewRepository mockRepository;

  setUp(() {
    mockRepository = MockIYearInReviewRepository();
    usecase = GenerateYearInReview(mockRepository);
  });

  const tYear = 2024;
  final tYearInReview = YearInReview(
    year: tYear,
    generatedAt: DateTime(2024, 12, 31),
    totalItemsConsumed: 50,
    totalBooks: 20,
    totalMovies: 15,
    totalTvSeries: 10,
    totalVideoGames: 3,
    totalAudiobooks: 2,
    totalPagesRead: 5000,
    averageBookLength: 250,
    averageReadingSpeed: 50,
    favoriteAuthor: 'Test Author',
    favoriteAuthorCount: 5,
    topGenres: const {'Fiction': 10, 'Science Fiction': 8},
    longestBook: 'Long Book',
    longestBookPages: 800,
    shortestBook: 'Short Book',
    shortestBookPages: 100,
    totalMovieMinutes: 1800,
    favoriteDirector: 'Test Director',
    favoriteDirectorCount: 3,
    topMovieGenres: const {'Action': 7, 'Drama': 5},
    longestMovieTitle: 'Long Movie',
    longestMovieMinutes: 180,
    totalAudiobookHours: 50,
    favoriteNarrator: 'Test Narrator',
    favoriteNarratorCount: 2,
    averageRating: 4.5,
    totalRatings: 45,
    fiveStarRatings: 10,
    highestRatedItem: 'Best Book',
    highestRatedItemType: 'book',
    highestRating: 5.0,
    longestStreak: 30,
    currentStreak: 15,
    totalReadingDays: 200,
    monthlyActivity: const {1: 10, 2: 15, 3: 20},
    mostProductiveMonth: 'March',
    mostProductiveMonthCount: 20,
    completionsByMonth: const {'2024-01': 10, '2024-02': 15, '2024-03': 20},
    itemsInProgress: 5,
    itemsPlanned: 10,
    uniqueAuthors: const ['Author 1', 'Author 2'],
    uniqueDirectors: const ['Director 1', 'Director 2'],
    uniqueNarrators: const ['Narrator 1'],
    totalUniqueCreators: 5,
  );

  group('GenerateYearInReview', () {
    test('should return cached year in review when cache exists', () async {
      // arrange
      when(mockRepository.getCachedYearInReview(any))
          .thenAnswer((_) async => Right(tYearInReview));

      // act
      final result = await usecase(tYear);

      // assert
      expect(result, Right(tYearInReview));
      verify(mockRepository.getCachedYearInReview(tYear));
      verifyNever(mockRepository.generateYearInReview(any));
      verifyNever(mockRepository.cacheYearInReview(any));
    });

    test('should generate and cache new year in review when cache fails', () async {
      // arrange
      when(mockRepository.getCachedYearInReview(any))
          .thenAnswer((_) async => const Left(CacheFailure('No cache')));
      when(mockRepository.generateYearInReview(any))
          .thenAnswer((_) async => Right(tYearInReview));
      when(mockRepository.cacheYearInReview(any))
          .thenAnswer((_) async => const Right(unit));

      // act
      final result = await usecase(tYear);

      // assert
      expect(result, Right(tYearInReview));
      verify(mockRepository.getCachedYearInReview(tYear));
      verify(mockRepository.generateYearInReview(tYear));
      verify(mockRepository.cacheYearInReview(tYearInReview));
    });

    test('should return failure when generation fails', () async {
      // arrange
      when(mockRepository.getCachedYearInReview(any))
          .thenAnswer((_) async => const Left(CacheFailure('No cache')));
      when(mockRepository.generateYearInReview(any))
          .thenAnswer((_) async => const Left(ServerFailure('Generation failed')));

      // act
      final result = await usecase(tYear);

      // assert
      expect(result, const Left(ServerFailure('Generation failed')));
      verify(mockRepository.getCachedYearInReview(tYear));
      verify(mockRepository.generateYearInReview(tYear));
      verifyNever(mockRepository.cacheYearInReview(any));
    });

    test('should return generated data even if caching fails', () async {
      // arrange
      when(mockRepository.getCachedYearInReview(any))
          .thenAnswer((_) async => const Left(CacheFailure('No cache')));
      when(mockRepository.generateYearInReview(any))
          .thenAnswer((_) async => Right(tYearInReview));
      when(mockRepository.cacheYearInReview(any))
          .thenAnswer((_) async => const Left(CacheFailure('Cache write failed')));

      // act
      final result = await usecase(tYear);

      // assert
      // The use case should still return the generated data even if caching fails
      expect(result, Right(tYearInReview));
      verify(mockRepository.getCachedYearInReview(tYear));
      verify(mockRepository.generateYearInReview(tYear));
      verify(mockRepository.cacheYearInReview(tYearInReview));
    });
  });
}

