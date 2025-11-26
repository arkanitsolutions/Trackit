import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_streak.dart';

abstract class IStreakRepository {
  Future<Either<Failure, ReadingStreak>> getStreak();
  Future<Either<Failure, ReadingStreak>> recordReadingActivity();
  Future<Either<Failure, ReadingStreak>> updateStreak(ReadingStreak streak);
}

