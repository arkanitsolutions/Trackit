import 'package:equatable/equatable.dart';
import '../../domain/entities/review.dart';

abstract class ReviewsEvent extends Equatable {
  const ReviewsEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllReviewsEvent extends ReviewsEvent {}

class LoadReviewByMediaIdEvent extends ReviewsEvent {
  final String mediaId;

  const LoadReviewByMediaIdEvent(this.mediaId);

  @override
  List<Object?> get props => [mediaId];
}

class CreateReviewEvent extends ReviewsEvent {
  final Review review;

  const CreateReviewEvent(this.review);

  @override
  List<Object?> get props => [review];
}

class UpdateReviewEvent extends ReviewsEvent {
  final Review review;

  const UpdateReviewEvent(this.review);

  @override
  List<Object?> get props => [review];
}

class DeleteReviewEvent extends ReviewsEvent {
  final String id;

  const DeleteReviewEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterReviewsByRatingEvent extends ReviewsEvent {
  final double minRating;

  const FilterReviewsByRatingEvent(this.minRating);

  @override
  List<Object?> get props => [minRating];
}

class FilterReviewsByTagEvent extends ReviewsEvent {
  final String tag;

  const FilterReviewsByTagEvent(this.tag);

  @override
  List<Object?> get props => [tag];
}

