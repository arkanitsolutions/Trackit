import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/reading_timer/domain/entities/reading_session.dart';
import 'package:alltracker/features/reading_timer/domain/repositories/i_reading_session_repository.dart';
import 'package:alltracker/features/reading_timer/domain/usecases/start_session_usecase.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'start_session_usecase_test.mocks.dart';

@GenerateMocks([IReadingSessionRepository])
void main() {
  late StartSessionUseCase usecase;
  late MockIReadingSessionRepository mockRepository;

  setUp(() {
    mockRepository = MockIReadingSessionRepository();
    usecase = StartSessionUseCase(mockRepository);
  });

  final testSession = ReadingSession(
    id: '1',
    mediaId: '123',
    mediaTitle: 'The Hobbit',
    startTime: DateTime(2024, 1, 1, 10, 0),
    endTime: null,
    durationSeconds: 0,
  );

  test('should start reading session successfully', () async {
    // arrange
    when(mockRepository.startSession(any, any))
        .thenAnswer((_) async => Right(testSession));

    // act
    final result = await usecase('123', 'The Hobbit');

    // assert
    expect(result, Right(testSession));
    verify(mockRepository.startSession('123', 'The Hobbit'));
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return CacheFailure when starting session fails', () async {
    // arrange
    when(mockRepository.startSession(any, any))
        .thenAnswer((_) async => const Left(CacheFailure('Failed to start session')));

    // act
    final result = await usecase('123', 'The Hobbit');

    // assert
    expect(result, const Left(CacheFailure('Failed to start session')));
    verify(mockRepository.startSession('123', 'The Hobbit'));
    verifyNoMoreInteractions(mockRepository);
  });
}

