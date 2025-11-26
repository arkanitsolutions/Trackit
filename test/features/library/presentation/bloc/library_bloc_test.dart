import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:alltracker/core/error/failures.dart';
import 'package:alltracker/features/library/domain/entities/book.dart';
import 'package:alltracker/features/library/domain/entities/media_item.dart';
import 'package:alltracker/features/library/domain/usecases/get_library_usecase.dart';
import 'package:alltracker/features/library/domain/usecases/add_media_item_usecase.dart';
import 'package:alltracker/features/library/domain/usecases/delete_media_item_usecase.dart';
import 'package:alltracker/features/library/presentation/bloc/library_bloc.dart';
import 'package:alltracker/features/library/presentation/bloc/library_event.dart';
import 'package:alltracker/features/library/presentation/bloc/library_state.dart';

@GenerateMocks([GetLibraryUseCase, AddMediaItemUseCase, DeleteMediaItemUseCase])
import 'library_bloc_test.mocks.dart';

void main() {
  late LibraryBloc bloc;
  late MockGetLibraryUseCase mockGetLibraryUseCase;
  late MockAddMediaItemUseCase mockAddMediaItemUseCase;
  late MockDeleteMediaItemUseCase mockDeleteMediaItemUseCase;

  setUp(() {
    mockGetLibraryUseCase = MockGetLibraryUseCase();
    mockAddMediaItemUseCase = MockAddMediaItemUseCase();
    mockDeleteMediaItemUseCase = MockDeleteMediaItemUseCase();
    bloc = LibraryBloc(
      mockGetLibraryUseCase,
      mockAddMediaItemUseCase,
      mockDeleteMediaItemUseCase,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('LibraryBloc', () {
    final tBook = Book(
      id: '1',
      title: 'Test Book',
      status: 'todo',
      addedDate: DateTime.now(),
    );

    final List<MediaItem> tMediaList = [tBook];

    test('initial state should be LibraryInitial', () {
      expect(bloc.state, equals(LibraryInitial()));
    });

    blocTest<LibraryBloc, LibraryState>(
      'should emit [LibraryLoading, LibraryLoaded] when LoadLibraryEvent is successful',
      build: () {
        when(mockGetLibraryUseCase(type: anyNamed('type')))
            .thenAnswer((_) async => Right(tMediaList));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLibraryEvent()),
      expect: () => [
        LibraryLoading(),
        LibraryLoaded(items: tMediaList),
      ],
      verify: (_) {
        verify(mockGetLibraryUseCase(type: null));
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'should emit [LibraryLoading, LibraryError] when LoadLibraryEvent fails',
      build: () {
        when(mockGetLibraryUseCase(type: anyNamed('type')))
            .thenAnswer((_) async => const Left(CacheFailure('Database error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadLibraryEvent()),
      expect: () => [
        LibraryLoading(),
        const LibraryError('Database error'),
      ],
    );

    blocTest<LibraryBloc, LibraryState>(
      'should emit [LibraryLoading, LibraryLoaded] when AddMediaItemEvent is successful',
      build: () {
        when(mockAddMediaItemUseCase(any))
            .thenAnswer((_) async => Right(tBook));
        when(mockGetLibraryUseCase(type: anyNamed('type')))
            .thenAnswer((_) async => Right(tMediaList));
        return bloc;
      },
      act: (bloc) => bloc.add(AddMediaItemEvent(tBook)),
      expect: () => [
        LibraryLoading(),
        LibraryLoaded(items: tMediaList),
      ],
      verify: (_) {
        verify(mockAddMediaItemUseCase(tBook));
        verify(mockGetLibraryUseCase(type: null));
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'should emit [LibraryLoading, LibraryLoaded] when DeleteMediaItemEvent is successful',
      build: () {
        when(mockDeleteMediaItemUseCase('1'))
            .thenAnswer((_) async => const Right(null));
        when(mockGetLibraryUseCase(type: anyNamed('type')))
            .thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteMediaItemEvent('1')),
      expect: () => [
        LibraryLoading(),
        const LibraryLoaded(items: []),
      ],
      verify: (_) {
        verify(mockDeleteMediaItemUseCase('1'));
        verify(mockGetLibraryUseCase(type: null));
      },
    );
  });
}

