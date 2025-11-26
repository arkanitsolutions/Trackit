import 'package:equatable/equatable.dart';
import '../../domain/entities/review.dart';

abstract class ReviewsState extends Equatable {
  const ReviewsState();

  @override
  List<Object?> get props => [];
}

class ReviewsInitial extends ReviewsState {}

class ReviewsLoading extends ReviewsState {}

class ReviewsLoaded extends ReviewsState {
  final List<Review> reviews;

  const ReviewsLoaded(this.reviews);

  @override
  List<Object?> get props => [reviews];
}

class ReviewLoaded extends ReviewsState {
  final Review? review;

  const ReviewLoaded(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewCreated extends ReviewsState {
  final Review review;

  const ReviewCreated(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewUpdated extends ReviewsState {
  final Review review;

  const ReviewUpdated(this.review);

  @override
  List<Object?> get props => [review];
}

class ReviewDeleted extends ReviewsState {}

class ReviewsError extends ReviewsState {
  final String message;

  const ReviewsError(this.message);

  @override
  List<Object?> get props => [message];
}

