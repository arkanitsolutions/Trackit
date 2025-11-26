import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/review.dart';
import '../repositories/i_review_repository.dart';

@injectable
class GetAllReviewsUseCase {
  final IReviewRepository repository;

  GetAllReviewsUseCase(this.repository);

  Future<Either<Failure, List<Review>>> call() {
    return repository.getAllReviews();
  }
}

