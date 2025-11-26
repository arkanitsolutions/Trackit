import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_streak.dart';
import '../repositories/i_streak_repository.dart';

@injectable
class RecordReadingActivityUseCase {
  final IStreakRepository repository;

  RecordReadingActivityUseCase(this.repository);

  Future<Either<Failure, ReadingStreak>> call() {
    return repository.recordReadingActivity();
  }
}

