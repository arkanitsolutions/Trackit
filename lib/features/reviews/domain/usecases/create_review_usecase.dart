import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/review.dart';
import '../repositories/i_review_repository.dart';

@injectable
class CreateReviewUseCase {
  final IReviewRepository repository;

  CreateReviewUseCase(this.repository);

  Future<Either<Failure, Review>> call(Review review) {
    return repository.createReview(review);
  }
}

