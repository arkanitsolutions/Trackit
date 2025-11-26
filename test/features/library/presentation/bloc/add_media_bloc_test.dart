import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/library/domain/entities/media_item.dart';
import 'package:alltracker/features/library/domain/entities/movie.dart';
import 'package:alltracker/features/library/domain/usecases/search_media_usecase.dart';
import 'package:alltracker/features/library/domain/usecases/update_progress_usecase.dart';
import 'package:alltracker/features/library/presentation/bloc/add_media_bloc.dart';
import 'package:alltracker/features/library/presentation/bloc/add_media_event.dart';
import 'package:alltracker/features/library/presentation/bloc/add_media_state.dart';

@GenerateMocks([SearchMediaUseCase, UpdateProgressUseCase])
import 'add_media_bloc_test.mocks.dart';

void main() {
  late AddMediaBloc bloc;
  late MockSearchMediaUseCase mockSearchMediaUseCase;
  late MockUpdateProgressUseCase mockUpdateProgressUseCase;

  setUp(() {
    mockSearchMediaUseCase = MockSearchMediaUseCase();
    mockUpdateProgressUseCase = MockUpdateProgressUseCase();
    bloc = AddMediaBloc(mockSearchMediaUseCase, mockUpdateProgressUseCase);
  });

  tearDown(() {
    bloc.close();
  });

  group('AddMediaBloc', () {
    final tBook = Book(
      id: '1',
      title: 'Test Book',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    final tMovie = Movie(
      id: '2',
      title: 'Test Movie',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    final List<MediaItem> tBookList = [tBook];
    final List<MediaItem> tMovieList = [tMovie];

    test('initial state should be AddMediaInitial', () {
      expect(bloc.state, equals(AddMediaInitial()));
    });

    group('SearchBooksEvent', () {
      const tQuery = 'Test Book';

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaSearchResults] when search is successful',
        build: () {
          when(mockSearchMediaUseCase.searchBooksByTitle(any))
              .thenAnswer((_) async => Right(tBookList));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchBooksEvent(tQuery)),
        expect: () => [
          AddMediaSearching(),
          AddMediaSearchResults(tBookList),
        ],
        verify: (_) {
          verify(mockSearchMediaUseCase.searchBooksByTitle(tQuery));
        },
      );

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaError] when search fails',
        build: () {
          when(mockSearchMediaUseCase.searchBooksByTitle(any))
              .thenAnswer((_) async => const Left(ServerFailure('Network error')));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchBooksEvent(tQuery)),
        expect: () => [
          AddMediaSearching(),
          const AddMediaError('Network error'),
        ],
      );

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit empty results when no books found',
        build: () {
          when(mockSearchMediaUseCase.searchBooksByTitle(any))
              .thenAnswer((_) async => const Right([]));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchBooksEvent(tQuery)),
        expect: () => [
          AddMediaSearching(),
          const AddMediaSearchResults([]),
        ],
      );
    });

    group('SearchMoviesEvent', () {
      const tQuery = 'Test Movie';

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaSearchResults] when search is successful',
        build: () {
          when(mockSearchMediaUseCase.searchMoviesByTitle(any))
              .thenAnswer((_) async => Right(tMovieList));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchMoviesEvent(tQuery)),
        expect: () => [
          AddMediaSearching(),
          AddMediaSearchResults(tMovieList),
        ],
        verify: (_) {
          verify(mockSearchMediaUseCase.searchMoviesByTitle(tQuery));
        },
      );

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaError] when search fails',
        build: () {
          when(mockSearchMediaUseCase.searchMoviesByTitle(any))
              .thenAnswer((_) async => const Left(ServerFailure('TMDB API error')));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchMoviesEvent(tQuery)),
        expect: () => [
          AddMediaSearching(),
          const AddMediaError('TMDB API error'),
        ],
      );
    });

    group('SearchBookByISBNEvent', () {
      const tIsbn = '1234567890';

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaSearchResults] when search is successful',
        build: () {
          when(mockSearchMediaUseCase.searchBookByISBN(any))
              .thenAnswer((_) async => Right(tBook));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchBookByISBNEvent(tIsbn)),
        expect: () => [
          AddMediaSearching(),
          AddMediaSearchResults([tBook]),
        ],
        verify: (_) {
          verify(mockSearchMediaUseCase.searchBookByISBN(tIsbn));
        },
      );

      blocTest<AddMediaBloc, AddMediaState>(
        'should emit [AddMediaSearching, AddMediaError] when search fails',
        build: () {
          when(mockSearchMediaUseCase.searchBookByISBN(any))
              .thenAnswer((_) async => const Left(ServerFailure('Book not found')));
          return bloc;
        },
        act: (bloc) => bloc.add(const SearchBookByISBNEvent(tIsbn)),
        expect: () => [
          AddMediaSearching(),
          const AddMediaError('Book not found'),
        ],
      );
    });

    group('ClearSearchEvent', () {
      blocTest<AddMediaBloc, AddMediaState>(
        'should emit AddMediaInitial when clear search is triggered',
        build: () => bloc,
        act: (bloc) => bloc.add(const ClearSearchEvent()),
        expect: () => [
          AddMediaInitial(),
        ],
      );
    });
  });
}

