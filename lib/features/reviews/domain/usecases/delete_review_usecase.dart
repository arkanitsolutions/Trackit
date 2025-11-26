import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_review_repository.dart';

@injectable
class DeleteReviewUseCase {
  final IReviewRepository repository;

  DeleteReviewUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) {
    return repository.deleteReview(id);
  }
}

