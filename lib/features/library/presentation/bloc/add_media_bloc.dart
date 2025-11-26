import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/audiobook.dart';
import '../../domain/entities/tv_series.dart';
import '../../domain/entities/video_game.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/usecases/search_media_usecase.dart';
import '../../domain/usecases/update_progress_usecase.dart';
import 'add_media_event.dart';
import 'add_media_state.dart';

@injectable
class AddMediaBloc extends Bloc<AddMediaEvent, AddMediaState> {
  final SearchMediaUseCase _searchMediaUseCase;
  final UpdateProgressUseCase _updateProgressUseCase;
  final _uuid = const Uuid();

  AddMediaBloc(
    this._searchMediaUseCase,
    this._updateProgressUseCase,
  ) : super(AddMediaInitial()) {
    on<SearchBooksEvent>(_onSearchBooks);
    on<SearchMoviesEvent>(_onSearchMovies);
    on<SearchTvSeriesEvent>(_onSearchTvSeries);
    on<SearchGamesEvent>(_onSearchGames);
    on<SearchBookByISBNEvent>(_onSearchBookByISBN);
    on<ClearSearchEvent>(_onClearSearch);
    on<CreateCustomMediaEvent>(_onCreateCustomMedia);
  }

  Future<void> _onSearchBooks(
    SearchBooksEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaSearching());

    final result = await _searchMediaUseCase.searchBooksByTitle(event.query);

    result.fold(
      (failure) => emit(AddMediaError(failure.message)),
      (items) => emit(AddMediaSearchResults(items)),
    );
  }

  Future<void> _onSearchMovies(
    SearchMoviesEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaSearching());

    final result = await _searchMediaUseCase.searchMoviesByTitle(event.query);

    result.fold(
      (failure) => emit(AddMediaError(failure.message)),
      (items) => emit(AddMediaSearchResults(items)),
    );
  }

  Future<void> _onSearchTvSeries(
    SearchTvSeriesEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaSearching());

    final result = await _searchMediaUseCase.searchTvSeriesByTitle(event.query);

    result.fold(
      (failure) => emit(AddMediaError(failure.message)),
      (items) => emit(AddMediaSearchResults(items)),
    );
  }

  Future<void> _onSearchGames(
    SearchGamesEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaSearching());

    final result = await _searchMediaUseCase.searchGamesByTitle(event.query);

    result.fold(
      (failure) => emit(AddMediaError(failure.message)),
      (items) => emit(AddMediaSearchResults(items)),
    );
  }

  Future<void> _onSearchBookByISBN(
    SearchBookByISBNEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaSearching());

    final result = await _searchMediaUseCase.searchBookByISBN(event.isbn);

    result.fold(
      (failure) => emit(AddMediaError(failure.message)),
      (item) => emit(AddMediaSearchResults([item])),
    );
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    emit(AddMediaInitial());
  }

  Future<void> _onCreateCustomMedia(
    CreateCustomMediaEvent event,
    Emitter<AddMediaState> emit,
  ) async {
    try {
      emit(AddMediaSearching());

      final now = DateTime.now();
      final id = _uuid.v4();

      // Create the appropriate media item based on type
      switch (event.type) {
        case 'book':
          // Determine status based on progress
          String status = 'todo';
          final progressPercentage = event.customFields['initialProgressPercentage'] as double?;
          if (progressPercentage != null && progressPercentage > 0) {
            status = progressPercentage >= 1.0 ? 'done' : 'in_progress';
          }

          final book = Book(
            id: id,
            title: event.title,
            coverUrl: event.coverImagePath,
            description: event.description,
            addedDate: now,
            status: status,
            author: event.customFields['author'] as String?,
            isbn: event.customFields['isbn'] as String?,
            pageCount: event.customFields['pageCount'] as int?,
            publisher: event.customFields['publisher'] as String?,
            language: event.customFields['language'] as String?,
            filePath: event.customFields['filePath'] as String?,
            categories: (event.customFields['categories'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            tags: (event.customFields['tags'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
          );

          // Save initial reading progress if provided
          if (progressPercentage != null && progressPercentage > 0) {
            final position = event.customFields['initialProgressPosition'] as String? ?? '';
            final progress = ReadingProgress(
              id: _uuid.v4(),
              mediaId: id,
              position: position,
              progressPercentage: progressPercentage,
              lastUpdated: now,
            );
            await _updateProgressUseCase(progress);
          }

          emit(AddMediaSearchResults([book]));
          break;

        case 'movie':
          final movie = Movie(
            id: id,
            title: event.title,
            coverUrl: event.coverImagePath,
            description: event.description,
            addedDate: now,
            status: 'todo',
            director: event.customFields['director'] as String?,
            runtime: event.customFields['runtime'] as int?,
            releaseYear: event.customFields['releaseYear'] as int?,
            genres: (event.customFields['genres'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            cast: (event.customFields['cast'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            tags: (event.customFields['tags'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
          );
          emit(AddMediaSearchResults([movie]));
          break;

        case 'audiobook':
          final audiobook = AudioBook(
            id: id,
            title: event.title,
            coverUrl: event.coverImagePath,
            description: event.description,
            addedDate: now,
            status: 'todo',
            author: event.customFields['author'] as String?,
            narrator: event.customFields['narrator'] as String?,
            durationSeconds: event.customFields['durationSeconds'] as int?,
            publisher: event.customFields['publisher'] as String?,
            language: event.customFields['language'] as String?,
            categories: (event.customFields['categories'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            tags: (event.customFields['tags'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
          );
          emit(AddMediaSearchResults([audiobook]));
          break;

        case 'tv_series':
          final tvSeries = TvSeries(
            id: id,
            title: event.title,
            coverUrl: event.coverImagePath,
            description: event.description,
            addedDate: now,
            status: 'todo',
            creator: event.customFields['creator'] as String?,
            totalSeasons: event.customFields['totalSeasons'] as int?,
            totalEpisodes: event.customFields['totalEpisodes'] as int?,
            currentSeason: event.customFields['currentSeason'] as int?,
            currentEpisode: event.customFields['currentEpisode'] as int?,
            genres: (event.customFields['genres'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            cast: (event.customFields['cast'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            tags: (event.customFields['tags'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
          );
          emit(AddMediaSearchResults([tvSeries]));
          break;

        case 'video_game':
          final videoGame = VideoGame(
            id: id,
            title: event.title,
            coverUrl: event.coverImagePath,
            description: event.description,
            addedDate: now,
            status: 'todo',
            developers: event.customFields['developer'] != null
                ? [event.customFields['developer'] as String]
                : [],
            platforms: event.customFields['platform'] != null
                ? [event.customFields['platform'] as String]
                : [],
            genres: (event.customFields['genres'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
            tags: (event.customFields['tags'] as List<dynamic>?)
                    ?.map((e) => e.toString())
                    .toList() ??
                [],
          );
          emit(AddMediaSearchResults([videoGame]));
          break;

        default:
          emit(const AddMediaError('Invalid media type'));
      }
    } catch (e) {
      emit(AddMediaError('Failed to create custom media: $e'));
    }
  }
}

