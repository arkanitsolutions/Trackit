import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/create_quote_usecase.dart';
import '../../domain/usecases/delete_quote_usecase.dart';
import '../../domain/usecases/get_all_quotes_usecase.dart';
import '../../domain/usecases/get_quotes_by_media_id_usecase.dart';
import '../../domain/usecases/update_quote_usecase.dart';
import '../../../quotes/domain/repositories/i_quote_repository.dart';
import 'quotes_event.dart';
import 'quotes_state.dart';

@injectable
class QuotesBloc extends Bloc<QuotesEvent, QuotesState> {
  final CreateQuoteUseCase createQuoteUseCase;
  final UpdateQuoteUseCase updateQuoteUseCase;
  final DeleteQuoteUseCase deleteQuoteUseCase;
  final GetAllQuotesUseCase getAllQuotesUseCase;
  final GetQuotesByMediaIdUseCase getQuotesByMediaIdUseCase;
  final IQuoteRepository repository;

  QuotesBloc({
    required this.createQuoteUseCase,
    required this.updateQuoteUseCase,
    required this.deleteQuoteUseCase,
    required this.getAllQuotesUseCase,
    required this.getQuotesByMediaIdUseCase,
    required this.repository,
  }) : super(QuotesInitial()) {
    on<LoadAllQuotes>(_onLoadAllQuotes);
    on<LoadQuotesByMediaId>(_onLoadQuotesByMediaId);
    on<LoadFavoriteQuotes>(_onLoadFavoriteQuotes);
    on<CreateQuote>(_onCreateQuote);
    on<UpdateQuote>(_onUpdateQuote);
    on<DeleteQuote>(_onDeleteQuote);
    on<ToggleFavorite>(_onToggleFavorite);
    on<SearchQuotes>(_onSearchQuotes);
    on<FilterByTag>(_onFilterByTag);
  }

  Future<void> _onLoadAllQuotes(
    LoadAllQuotes event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await getAllQuotesUseCase();
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(QuotesLoaded(quotes)),
    );
  }

  Future<void> _onLoadQuotesByMediaId(
    LoadQuotesByMediaId event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await getQuotesByMediaIdUseCase(event.mediaId);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(QuotesLoaded(quotes)),
    );
  }

  Future<void> _onLoadFavoriteQuotes(
    LoadFavoriteQuotes event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await repository.getFavoriteQuotes();
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(QuotesLoaded(quotes)),
    );
  }

  Future<void> _onCreateQuote(
    CreateQuote event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await createQuoteUseCase(event.quote);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quote) {
        emit(QuoteCreated(quote));
        add(LoadAllQuotes());
      },
    );
  }

  Future<void> _onUpdateQuote(
    UpdateQuote event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await updateQuoteUseCase(event.quote);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quote) {
        emit(QuoteUpdated(quote));
        add(LoadAllQuotes());
      },
    );
  }

  Future<void> _onDeleteQuote(
    DeleteQuote event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await deleteQuoteUseCase(event.id);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (_) {
        emit(QuoteDeleted());
        add(LoadAllQuotes());
      },
    );
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<QuotesState> emit,
  ) async {
    final updatedQuote = event.quote.copyWith(
      isFavorite: !event.quote.isFavorite,
      updatedAt: DateTime.now(),
    );
    add(UpdateQuote(updatedQuote));
  }

  Future<void> _onSearchQuotes(
    SearchQuotes event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await repository.searchQuotes(event.query);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(QuotesLoaded(quotes)),
    );
  }

  Future<void> _onFilterByTag(
    FilterByTag event,
    Emitter<QuotesState> emit,
  ) async {
    emit(QuotesLoading());
    final result = await repository.getQuotesByTag(event.tag);
    result.fold(
      (failure) => emit(QuotesError(failure.message)),
      (quotes) => emit(QuotesLoaded(quotes)),
    );
  }
}

