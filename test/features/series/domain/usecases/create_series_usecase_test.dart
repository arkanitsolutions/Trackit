import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/series/domain/entities/series.dart';
import 'package:alltracker/features/series/domain/repositories/i_series_repository.dart';
import 'package:alltracker/features/series/domain/usecases/create_series_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'create_series_usecase_test.mocks.dart';

@GenerateMocks([ISeriesRepository])
void main() {
  late CreateSeriesUseCase usecase;
  late MockISeriesRepository mockRepository;

  setUp(() {
    mockRepository = MockISeriesRepository();
    usecase = CreateSeriesUseCase(mockRepository);
  });

  final testSeries = Series(
    id: '1',
    name: 'The Lord of the Rings',
    mediaType: 'book',
    author: 'J.R.R. Tolkien',
    totalItems: 3,
    mediaItemIds: const [],
    createdAt: DateTime(2024, 1, 1),
  );

  test('should create series successfully', () async {
    // arrange
    when(mockRepository.createSeries(any))
        .thenAnswer((_) async => Right(testSeries));

    // act
    final result = await usecase(testSeries);

    // assert
    expect(result, Right(testSeries));
    verify(mockRepository.createSeries(testSeries));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return CacheFailure when creation fails', () async {
    // arrange
    when(mockRepository.createSeries(any))
        .thenAnswer((_) async => const Left(CacheFailure('Failed to create series')));

    // act
    final result = await usecase(testSeries);

    // assert
    expect(result, const Left(CacheFailure('Failed to create series')));
    verify(mockRepository.createSeries(testSeries));
    verifyNoMoreInteractions(mockRepository);
  });
}

