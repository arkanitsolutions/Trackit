import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/review.dart';
import '../repositories/i_review_repository.dart';

@injectable
class GetReviewByMediaIdUseCase {
  final IReviewRepository repository;

  GetReviewByMediaIdUseCase(this.repository);

  Future<Either<Failure, Review?>> call(String mediaId) {
    return repository.getReviewByMediaId(mediaId);
  }
}

