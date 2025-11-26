import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/recommendations/domain/entities/recommendation.dart';
import 'package:alltracker/features/recommendations/domain/repositories/i_recommendation_repository.dart';
import 'package:alltracker/features/recommendations/domain/usecases/get_recommendations_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'get_recommendations_usecase_test.mocks.dart';

@GenerateMocks([IRecommendationRepository])
void main() {
  late GetRecommendationsUseCase usecase;
  late MockIRecommendationRepository mockRepository;

  setUp(() {
    mockRepository = MockIRecommendationRepository();
    usecase = GetRecommendationsUseCase(mockRepository);
  });

  final testBook = Book(
    id: '1',
    title: 'The Hobbit',
    author: 'J.R.R. Tolkien',
    isbn: '9780547928227',
    categories: const ['Fantasy'],
    status: 'todo',
    addedDate: DateTime(2024, 1, 1),
  );

  final testRecommendations = [
    Recommendation(
      item: testBook,
      reason: 'Based on your reading history',
      score: 0.95,
      tags: const [],
    ),
  ];

  test('should get recommendations successfully', () async {
    // arrange
    when(mockRepository.getRecommendations(limit: anyNamed('limit')))
        .thenAnswer((_) async => Right(testRecommendations));

    // act
    final result = await usecase();

    // assert
    expect(result, Right(testRecommendations));
    verify(mockRepository.getRecommendations(limit: 10));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return CacheFailure when getting recommendations fails', () async {
    // arrange
    when(mockRepository.getRecommendations(limit: anyNamed('limit')))
        .thenAnswer((_) async => const Left(CacheFailure('Failed to get recommendations')));

    // act
    final result = await usecase();

    // assert
    expect(result, const Left(CacheFailure('Failed to get recommendations')));
    verify(mockRepository.getRecommendations(limit: 10));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return empty list when no recommendations available', () async {
    // arrange
    when(mockRepository.getRecommendations(limit: anyNamed('limit')))
        .thenAnswer((_) async => const Right(<Recommendation>[]));

    // act
    final result = await usecase();

    // assert
    expect(result, const Right(<Recommendation>[]));
    verify(mockRepository.getRecommendations(limit: 10));
    verifyNoMoreInteractions(mockRepository);
  });
}

