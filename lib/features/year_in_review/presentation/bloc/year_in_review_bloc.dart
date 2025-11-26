import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/generate_year_in_review.dart';
import 'year_in_review_event.dart';
import 'year_in_review_state.dart';

@injectable
class YearInReviewBloc extends Bloc<YearInReviewEvent, YearInReviewState> {
  final GenerateYearInReview generateYearInReview;

  YearInReviewBloc({
    required this.generateYearInReview,
  }) : super(const YearInReviewInitial()) {
    on<LoadYearInReviewEvent>(_onLoadYearInReview);
    on<RefreshYearInReviewEvent>(_onRefreshYearInReview);
    on<LoadAvailableYearsEvent>(_onLoadAvailableYears);
  }

  Future<void> _onLoadYearInReview(
    LoadYearInReviewEvent event,
    Emitter<YearInReviewState> emit,
  ) async {
    emit(const YearInReviewLoading());

    final result = await generateYearInReview(event.year);

    result.fold(
      (failure) => emit(YearInReviewError(failure.message)),
      (yearInReview) async {
        // Also load available years
        final yearsResult = await generateYearInReview.repository.getAvailableYears();
        final years = yearsResult.fold(
          (_) => <int>[],
          (years) => years,
        );

        emit(YearInReviewLoaded(
          yearInReview: yearInReview,
          availableYears: years,
        ));
      },
    );
  }

  Future<void> _onRefreshYearInReview(
    RefreshYearInReviewEvent event,
    Emitter<YearInReviewState> emit,
  ) async {
    emit(const YearInReviewLoading());

    // Force regeneration by not using cache
    final result = await generateYearInReview.repository.generateYearInReview(event.year);

    result.fold(
      (failure) => emit(YearInReviewError(failure.message)),
      (yearInReview) async {
        // Cache the new result
        await generateYearInReview.repository.cacheYearInReview(yearInReview);

        // Also load available years
        final yearsResult = await generateYearInReview.repository.getAvailableYears();
        final years = yearsResult.fold(
          (_) => <int>[],
          (years) => years,
        );

        emit(YearInReviewLoaded(
          yearInReview: yearInReview,
          availableYears: years,
        ));
      },
    );
  }

  Future<void> _onLoadAvailableYears(
    LoadAvailableYearsEvent event,
    Emitter<YearInReviewState> emit,
  ) async {
    final result = await generateYearInReview.repository.getAvailableYears();

    result.fold(
      (failure) => emit(YearInReviewError(failure.message)),
      (years) => emit(AvailableYearsLoaded(years)),
    );
  }
}

