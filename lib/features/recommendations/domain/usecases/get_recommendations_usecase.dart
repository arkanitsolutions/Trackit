import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/recommendation.dart';
import '../repositories/i_recommendation_repository.dart';

@injectable
class GetRecommendationsUseCase {
  final IRecommendationRepository repository;

  GetRecommendationsUseCase(this.repository);

  Future<Either<Failure, List<Recommendation>>> call({int limit = 10}) {
    return repository.getRecommendations(limit: limit);
  }
}

