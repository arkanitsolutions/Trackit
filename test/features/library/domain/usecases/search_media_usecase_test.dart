import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/library/domain/entities/media_item.dart';
import 'package:alltracker/features/library/domain/entities/movie.dart';
import 'package:alltracker/features/library/domain/repositories/i_media_repository.dart';
import 'package:alltracker/features/library/domain/usecases/search_media_usecase.dart';

@GenerateMocks([IMediaRepository])
import 'search_media_usecase_test.mocks.dart';

void main() {
  late SearchMediaUseCase useCase;
  late MockIMediaRepository mockRepository;

  setUp(() {
    mockRepository = MockIMediaRepository();
    useCase = SearchMediaUseCase(mockRepository);
  });

  group('SearchMediaUseCase', () {
    final tBook = Book(
      id: '1',
      title: 'Test Book',
      status: 'todo',
      addedDate: DateTime.now(),
      isbn: '1234567890',
    );

    final tMovie = Movie(
      id: '2',
      title: 'Test Movie',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    final List<MediaItem> tBookList = [tBook];
    final List<MediaItem> tMovieList = [tMovie];

    group('searchBookByISBN', () {
      const tIsbn = '1234567890';

      test('should search book by ISBN from repository', () async {
        // arrange
        when(mockRepository.searchBookByISBN(any))
            .thenAnswer((_) async => Right(tBook));

        // act
        final result = await useCase.searchBookByISBN(tIsbn);

        // assert
        expect(result, Right(tBook));
        verify(mockRepository.searchBookByISBN(tIsbn));
        verifyNoMoreInteractions(mockRepository);
      });

      test('should return ServerFailure when API fails', () async {
        // arrange
        when(mockRepository.searchBookByISBN(any))
            .thenAnswer((_) async => const Left(ServerFailure('API error')));

        // act
        final result = await useCase.searchBookByISBN(tIsbn);

        // assert
        expect(result, const Left(ServerFailure('API error')));
        verify(mockRepository.searchBookByISBN(tIsbn));
        verifyNoMoreInteractions(mockRepository);
      });
    });

    group('searchBooksByTitle', () {
      const tTitle = 'Test Book';

      test('should search books by title from repository', () async {
        // arrange
        when(mockRepository.searchBooksByTitle(any))
            .thenAnswer((_) async => Right(tBookList));

        // act
        final result = await useCase.searchBooksByTitle(tTitle);

        // assert
        expect(result, Right(tBookList));
        verify(mockRepository.searchBooksByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });

      test('should return empty list when no books found', () async {
        // arrange
        when(mockRepository.searchBooksByTitle(any))
            .thenAnswer((_) async => const Right(<MediaItem>[]));

        // act
        final result = await useCase.searchBooksByTitle(tTitle);

        // assert
        expect(result, const Right(<MediaItem>[]));
        verify(mockRepository.searchBooksByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });

      test('should return ServerFailure when API fails', () async {
        // arrange
        when(mockRepository.searchBooksByTitle(any))
            .thenAnswer((_) async => const Left(ServerFailure('Network error')));

        // act
        final result = await useCase.searchBooksByTitle(tTitle);

        // assert
        expect(result, const Left(ServerFailure('Network error')));
        verify(mockRepository.searchBooksByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });
    });

    group('searchMoviesByTitle', () {
      const tTitle = 'Test Movie';

      test('should search movies by title from repository', () async {
        // arrange
        when(mockRepository.searchMoviesByTitle(any))
            .thenAnswer((_) async => Right(tMovieList));

        // act
        final result = await useCase.searchMoviesByTitle(tTitle);

        // assert
        expect(result, Right(tMovieList));
        verify(mockRepository.searchMoviesByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });

      test('should return empty list when no movies found', () async {
        // arrange
        when(mockRepository.searchMoviesByTitle(any))
            .thenAnswer((_) async => const Right(<MediaItem>[]));

        // act
        final result = await useCase.searchMoviesByTitle(tTitle);

        // assert
        expect(result, const Right(<MediaItem>[]));
        verify(mockRepository.searchMoviesByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });

      test('should return ServerFailure when API fails', () async {
        // arrange
        when(mockRepository.searchMoviesByTitle(any))
            .thenAnswer((_) async => const Left(ServerFailure('TMDB API error')));

        // act
        final result = await useCase.searchMoviesByTitle(tTitle);

        // assert
        expect(result, const Left(ServerFailure('TMDB API error')));
        verify(mockRepository.searchMoviesByTitle(tTitle));
        verifyNoMoreInteractions(mockRepository);
      });
    });
  });
}

