import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/recommendation.dart';

abstract class IRecommendationRepository {
  Future<Either<Failure, List<Recommendation>>> getRecommendations({int limit = 10});
}

