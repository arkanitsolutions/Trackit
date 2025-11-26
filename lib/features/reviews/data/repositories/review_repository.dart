import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/review.dart';
import '../../domain/repositories/i_review_repository.dart';
import '../models/review_model.dart';

@Injectable(as: IReviewRepository)
class ReviewRepository implements IReviewRepository {
  final Isar isar;

  ReviewRepository(this.isar);

  @override
  Future<Either<Failure, Review>> createReview(Review review) async {
    try {
      final model = ReviewModel.fromEntity(review);
      await isar.writeTxn(() async {
        await isar.reviewModels.put(model);
      });
      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to create review: $e'));
    }
  }

  @override
  Future<Either<Failure, Review>> updateReview(Review review) async {
    try {
      final existingModel = await isar.reviewModels
          .filter()
          .reviewIdEqualTo(review.id)
          .findFirst();

      if (existingModel == null) {
        return const Left(CacheFailure('Review not found'));
      }

      final updatedModel = ReviewModel.fromEntity(review)
        ..id = existingModel.id;

      await isar.writeTxn(() async {
        await isar.reviewModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to update review: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReview(String id) async {
    try {
      final model = await isar.reviewModels
          .filter()
          .reviewIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return const Left(CacheFailure('Review not found'));
      }

      await isar.writeTxn(() async {
        await isar.reviewModels.delete(model.id);
      });

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to delete review: $e'));
    }
  }

  @override
  Future<Either<Failure, Review?>> getReviewByMediaId(String mediaId) async {
    try {
      final model = await isar.reviewModels
          .filter()
          .mediaIdEqualTo(mediaId)
          .findFirst();

      return Right(model?.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get review: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Review>>> getAllReviews() async {
    try {
      final models = await isar.reviewModels
          .where()
          .sortByCreatedAtDesc()
          .findAll();

      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get reviews: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Review>>> getReviewsByRating(double minRating) async {
    try {
      final models = await isar.reviewModels
          .filter()
          .ratingGreaterThan(minRating - 0.01)
          .sortByCreatedAtDesc()
          .findAll();

      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get reviews by rating: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Review>>> getReviewsByTag(String tag) async {
    try {
      final allModels = await isar.reviewModels.where().findAll();
      final filteredModels = allModels.where((m) => m.tags.contains(tag)).toList();

      return Right(filteredModels.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get reviews by tag: $e'));
    }
  }
}

