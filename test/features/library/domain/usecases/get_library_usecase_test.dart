import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/library/domain/entities/media_item.dart';
import 'package:alltracker/features/library/domain/repositories/i_media_repository.dart';
import 'package:alltracker/features/library/domain/usecases/get_library_usecase.dart';

@GenerateMocks([IMediaRepository])
import 'get_library_usecase_test.mocks.dart';

void main() {
  late GetLibraryUseCase useCase;
  late MockIMediaRepository mockRepository;

  setUp(() {
    mockRepository = MockIMediaRepository();
    useCase = GetLibraryUseCase(mockRepository);
  });

  group('GetLibraryUseCase', () {
    final tBook = Book(
      id: '1',
      title: 'Test Book',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    final List<MediaItem> tMediaList = [tBook];

    test('should get all media items from repository when no type filter', () async {
      // arrange
      when(mockRepository.getAllItems())
          .thenAnswer((_) async => Right(tMediaList));

      // act
      final result = await useCase();

      // assert
      expect(result, Right(tMediaList));
      verify(mockRepository.getAllItems());
      verifyNoMoreInteractions(mockRepository);
    });

    test('should get filtered media items when type is specified', () async {
      // arrange
      when(mockRepository.getItemsByType('book'))
          .thenAnswer((_) async => Right(tMediaList));

      // act
      final result = await useCase(type: 'book');

      // assert
      expect(result, Right(tMediaList));
      verify(mockRepository.getItemsByType('book'));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return CacheFailure when repository fails', () async {
      // arrange
      when(mockRepository.getAllItems())
          .thenAnswer((_) async => const Left(CacheFailure('Database error')));

      // act
      final result = await useCase();

      // assert
      expect(result, const Left(CacheFailure('Database error')));
      verify(mockRepository.getAllItems());
      verifyNoMoreInteractions(mockRepository);
    });
  });
}

