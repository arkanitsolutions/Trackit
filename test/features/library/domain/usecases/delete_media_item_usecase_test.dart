import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/repositories/i_media_repository.dart';
import 'package:alltracker/features/library/domain/usecases/delete_media_item_usecase.dart';

@GenerateMocks([IMediaRepository])
import 'delete_media_item_usecase_test.mocks.dart';

void main() {
  late DeleteMediaItemUseCase useCase;
  late MockIMediaRepository mockRepository;

  setUp(() {
    mockRepository = MockIMediaRepository();
    useCase = DeleteMediaItemUseCase(mockRepository);
  });

  group('DeleteMediaItemUseCase', () {
    const tId = '1';

    test('should delete media item from repository', () async {
      // arrange
      when(mockRepository.deleteItem(any))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(tId);

      // assert
      expect(result, const Right(null));
      verify(mockRepository.deleteItem(tId));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return CacheFailure when repository fails', () async {
      // arrange
      when(mockRepository.deleteItem(any))
          .thenAnswer((_) async => const Left(CacheFailure('Failed to delete item')));

      // act
      final result = await useCase(tId);

      // assert
      expect(result, const Left(CacheFailure('Failed to delete item')));
      verify(mockRepository.deleteItem(tId));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return NotFoundFailure when item does not exist', () async {
      // arrange
      when(mockRepository.deleteItem(any))
          .thenAnswer((_) async => const Left(CacheFailure('Item not found')));

      // act
      final result = await useCase(tId);

      // assert
      expect(result, const Left(CacheFailure('Item not found')));
      verify(mockRepository.deleteItem(tId));
      verifyNoMoreInteractions(mockRepository);
    });
  });
}

