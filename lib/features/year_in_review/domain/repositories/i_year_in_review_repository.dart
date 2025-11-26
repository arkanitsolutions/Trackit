import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/year_in_review.dart';

abstract class IYearInReviewRepository {
  /// Generate Year in Review for a specific year
  Future<Either<Failure, YearInReview>> generateYearInReview(int year);
  
  /// Get all available years with data
  Future<Either<Failure, List<int>>> getAvailableYears();
  
  /// Get cached Year in Review for a specific year
  Future<Either<Failure, YearInReview?>> getCachedYearInReview(int year);
  
  /// Save Year in Review to cache
  Future<Either<Failure, Unit>> cacheYearInReview(YearInReview yearInReview);
}

