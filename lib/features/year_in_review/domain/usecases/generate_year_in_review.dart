import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/year_in_review.dart';
import '../repositories/i_year_in_review_repository.dart';

@lazySingleton
class GenerateYearInReview {
  final IYearInReviewRepository repository;

  GenerateYearInReview(this.repository);

  Future<Either<Failure, YearInReview>> call(int year) async {
    // First check if we have a cached version
    final cachedResult = await repository.getCachedYearInReview(year);
    
    return cachedResult.fold(
      (failure) async {
        // If cache fails, generate new one
        final generateResult = await repository.generateYearInReview(year);
        
        // Cache the generated result
        return generateResult.fold(
          (failure) => Left(failure),
          (yearInReview) async {
            await repository.cacheYearInReview(yearInReview);
            return Right(yearInReview);
          },
        );
      },
      (cached) async {
        if (cached != null) {
          // Return cached version
          return Right(cached);
        } else {
          // Generate new one
          final generateResult = await repository.generateYearInReview(year);
          
          // Cache the generated result
          return generateResult.fold(
            (failure) => Left(failure),
            (yearInReview) async {
              await repository.cacheYearInReview(yearInReview);
              return Right(yearInReview);
            },
          );
        }
      },
    );
  }
}

