import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/create_series_usecase.dart';
import '../../domain/usecases/update_series_usecase.dart';
import '../../domain/usecases/delete_series_usecase.dart';
import '../../domain/usecases/get_all_series_usecase.dart';
import '../../domain/usecases/add_book_to_series_usecase.dart';
import 'series_event.dart';
import 'series_state.dart';

@injectable
class SeriesBloc extends Bloc<SeriesEvent, SeriesState> {
  final CreateSeriesUseCase createSeriesUseCase;
  final UpdateSeriesUseCase updateSeriesUseCase;
  final DeleteSeriesUseCase deleteSeriesUseCase;
  final GetAllSeriesUseCase getAllSeriesUseCase;
  final AddBookToSeriesUseCase addBookToSeriesUseCase;

  SeriesBloc({
    required this.createSeriesUseCase,
    required this.updateSeriesUseCase,
    required this.deleteSeriesUseCase,
    required this.getAllSeriesUseCase,
    required this.addBookToSeriesUseCase,
  }) : super(SeriesInitial()) {
    on<LoadAllSeries>(_onLoadAllSeries);
    on<CreateSeries>(_onCreateSeries);
    on<UpdateSeries>(_onUpdateSeries);
    on<DeleteSeries>(_onDeleteSeries);
    on<AddBookToSeries>(_onAddBookToSeries);
    on<SearchSeries>(_onSearchSeries);
  }

  Future<void> _onLoadAllSeries(LoadAllSeries event, Emitter<SeriesState> emit) async {
    emit(SeriesLoading());
    final result = await getAllSeriesUseCase();
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (seriesList) => emit(SeriesLoaded(seriesList)),
    );
  }

  Future<void> _onCreateSeries(CreateSeries event, Emitter<SeriesState> emit) async {
    emit(SeriesLoading());
    final result = await createSeriesUseCase(event.series);
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (_) {
        emit(const SeriesOperationSuccess('Series created successfully'));
        add(LoadAllSeries());
      },
    );
  }

  Future<void> _onUpdateSeries(UpdateSeries event, Emitter<SeriesState> emit) async {
    emit(SeriesLoading());
    final result = await updateSeriesUseCase(event.series);
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (_) {
        emit(const SeriesOperationSuccess('Series updated successfully'));
        add(LoadAllSeries());
      },
    );
  }

  Future<void> _onDeleteSeries(DeleteSeries event, Emitter<SeriesState> emit) async {
    emit(SeriesLoading());
    final result = await deleteSeriesUseCase(event.id);
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (_) {
        emit(const SeriesOperationSuccess('Series deleted successfully'));
        add(LoadAllSeries());
      },
    );
  }

  Future<void> _onAddBookToSeries(AddBookToSeries event, Emitter<SeriesState> emit) async {
    final result = await addBookToSeriesUseCase(event.seriesId, event.bookId);
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (_) {
        emit(const SeriesOperationSuccess('Book added to series'));
        add(LoadAllSeries());
      },
    );
  }

  Future<void> _onSearchSeries(SearchSeries event, Emitter<SeriesState> emit) async {
    emit(SeriesLoading());
    final result = await getAllSeriesUseCase();
    result.fold(
      (failure) => emit(SeriesError(failure.message)),
      (allSeries) {
        final filtered = allSeries.where((s) =>
            s.name.toLowerCase().contains(event.query.toLowerCase()) ||
            (s.author?.toLowerCase().contains(event.query.toLowerCase()) ?? false)).toList();
        emit(SeriesLoaded(filtered));
      },
    );
  }
}

