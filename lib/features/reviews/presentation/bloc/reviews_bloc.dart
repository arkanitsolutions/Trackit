import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/create_review_usecase.dart';
import '../../domain/usecases/delete_review_usecase.dart';
import '../../domain/usecases/get_all_reviews_usecase.dart';
import '../../domain/usecases/get_review_by_media_id_usecase.dart';
import '../../domain/usecases/update_review_usecase.dart';
import '../../domain/repositories/i_review_repository.dart';
import 'reviews_event.dart';
import 'reviews_state.dart';

@injectable
class ReviewsBloc extends Bloc<ReviewsEvent, ReviewsState> {
  final CreateReviewUseCase createReviewUseCase;
  final UpdateReviewUseCase updateReviewUseCase;
  final DeleteReviewUseCase deleteReviewUseCase;
  final GetReviewByMediaIdUseCase getReviewByMediaIdUseCase;
  final GetAllReviewsUseCase getAllReviewsUseCase;
  final IReviewRepository repository;

  ReviewsBloc({
    required this.createReviewUseCase,
    required this.updateReviewUseCase,
    required this.deleteReviewUseCase,
    required this.getReviewByMediaIdUseCase,
    required this.getAllReviewsUseCase,
    required this.repository,
  }) : super(ReviewsInitial()) {
    on<LoadAllReviewsEvent>(_onLoadAllReviews);
    on<LoadReviewByMediaIdEvent>(_onLoadReviewByMediaId);
    on<CreateReviewEvent>(_onCreateReview);
    on<UpdateReviewEvent>(_onUpdateReview);
    on<DeleteReviewEvent>(_onDeleteReview);
    on<FilterReviewsByRatingEvent>(_onFilterByRating);
    on<FilterReviewsByTagEvent>(_onFilterByTag);
  }

  Future<void> _onLoadAllReviews(
    LoadAllReviewsEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await getAllReviewsUseCase();
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (reviews) => emit(ReviewsLoaded(reviews)),
    );
  }

  Future<void> _onLoadReviewByMediaId(
    LoadReviewByMediaIdEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await getReviewByMediaIdUseCase(event.mediaId);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (review) => emit(ReviewLoaded(review)),
    );
  }

  Future<void> _onCreateReview(
    CreateReviewEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await createReviewUseCase(event.review);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (review) => emit(ReviewCreated(review)),
    );
  }

  Future<void> _onUpdateReview(
    UpdateReviewEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await updateReviewUseCase(event.review);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (review) => emit(ReviewUpdated(review)),
    );
  }

  Future<void> _onDeleteReview(
    DeleteReviewEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await deleteReviewUseCase(event.id);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (_) => emit(ReviewDeleted()),
    );
  }

  Future<void> _onFilterByRating(
    FilterReviewsByRatingEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await repository.getReviewsByRating(event.minRating);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (reviews) => emit(ReviewsLoaded(reviews)),
    );
  }

  Future<void> _onFilterByTag(
    FilterReviewsByTagEvent event,
    Emitter<ReviewsState> emit,
  ) async {
    emit(ReviewsLoading());
    final result = await repository.getReviewsByTag(event.tag);
    result.fold(
      (failure) => emit(ReviewsError(failure.message)),
      (reviews) => emit(ReviewsLoaded(reviews)),
    );
  }
}

