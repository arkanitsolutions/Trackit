import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/library/domain/repositories/i_media_repository.dart';
import 'package:alltracker/features/library/domain/usecases/add_media_item_usecase.dart';

@GenerateMocks([IMediaRepository])
import 'add_media_item_usecase_test.mocks.dart';

void main() {
  late AddMediaItemUseCase useCase;
  late MockIMediaRepository mockRepository;

  setUp(() {
    mockRepository = MockIMediaRepository();
    useCase = AddMediaItemUseCase(mockRepository);
  });

  group('AddMediaItemUseCase', () {
    final tBook = Book(
      id: '1',
      title: 'Test Book',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    test('should add media item to repository', () async {
      // arrange
      when(mockRepository.addItem(any))
          .thenAnswer((_) async => Right(tBook));

      // act
      final result = await useCase(tBook);

      // assert
      expect(result, Right(tBook));
      verify(mockRepository.addItem(tBook));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository fails', () async {
      // arrange
      when(mockRepository.addItem(any))
          .thenAnswer((_) async => const Left(ServerFailure('Failed to add item')));

      // act
      final result = await useCase(tBook);

      // assert
      expect(result, const Left(ServerFailure('Failed to add item')));
      verify(mockRepository.addItem(tBook));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return CacheFailure when database fails', () async {
      // arrange
      when(mockRepository.addItem(any))
          .thenAnswer((_) async => const Left(CacheFailure('Database error')));

      // act
      final result = await useCase(tBook);

      // assert
      expect(result, const Left(CacheFailure('Database error')));
      verify(mockRepository.addItem(tBook));
      verifyNoMoreInteractions(mockRepository);
    });
  });
}

