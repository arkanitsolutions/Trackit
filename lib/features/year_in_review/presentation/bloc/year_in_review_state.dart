import 'package:equatable/equatable.dart';
import '../../domain/entities/year_in_review.dart';

abstract class YearInReviewState extends Equatable {
  const YearInReviewState();

  @override
  List<Object?> get props => [];
}

class YearInReviewInitial extends YearInReviewState {
  const YearInReviewInitial();
}

class YearInReviewLoading extends YearInReviewState {
  const YearInReviewLoading();
}

class YearInReviewLoaded extends YearInReviewState {
  final YearInReview yearInReview;
  final List<int> availableYears;

  const YearInReviewLoaded({
    required this.yearInReview,
    required this.availableYears,
  });

  @override
  List<Object?> get props => [yearInReview, availableYears];
}

class YearInReviewError extends YearInReviewState {
  final String message;

  const YearInReviewError(this.message);

  @override
  List<Object?> get props => [message];
}

class AvailableYearsLoaded extends YearInReviewState {
  final List<int> years;

  const AvailableYearsLoaded(this.years);

  @override
  List<Object?> get props => [years];
}

