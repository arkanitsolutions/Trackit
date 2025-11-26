import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/review.dart';

abstract class IReviewRepository {
  Future<Either<Failure, Review>> createReview(Review review);
  Future<Either<Failure, Review>> updateReview(Review review);
  Future<Either<Failure, void>> deleteReview(String id);
  Future<Either<Failure, Review?>> getReviewByMediaId(String mediaId);
  Future<Either<Failure, List<Review>>> getAllReviews();
  Future<Either<Failure, List<Review>>> getReviewsByRating(double minRating);
  Future<Either<Failure, List<Review>>> getReviewsByTag(String tag);
}

