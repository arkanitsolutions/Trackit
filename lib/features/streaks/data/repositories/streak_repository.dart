import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/reading_streak.dart';
import '../../domain/repositories/i_streak_repository.dart';
import '../models/reading_streak_model.dart';

@LazySingleton(as: IStreakRepository)
class StreakRepository implements IStreakRepository {
  final Isar isar;

  StreakRepository(this.isar);

  @override
  Future<Either<Failure, ReadingStreak>> getStreak() async {
    try {
      final model = await isar.readingStreakModels.where().findFirst();
      
      if (model == null) {
        // Create initial streak
        const initialStreak = ReadingStreak();
        final initialModel = ReadingStreakModel.fromEntity(initialStreak);
        await isar.writeTxn(() async {
          await isar.readingStreakModels.put(initialModel);
        });
        return const Right(initialStreak);
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get streak: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReadingStreak>> recordReadingActivity() async {
    try {
      final model = await isar.readingStreakModels.where().findFirst();
      
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (model == null) {
        // Create new streak
        final newStreak = ReadingStreak(
          currentStreak: 1,
          longestStreak: 1,
          lastReadDate: today,
          readingDates: [today],
        );
        final newModel = ReadingStreakModel.fromEntity(newStreak);
        await isar.writeTxn(() async {
          await isar.readingStreakModels.put(newModel);
        });
        return Right(newStreak);
      }

      // Check if already read today
      if (model.lastReadDate != null) {
        final lastRead = DateTime(
          model.lastReadDate!.year,
          model.lastReadDate!.month,
          model.lastReadDate!.day,
        );

        if (lastRead == today) {
          // Already read today, no change
          return Right(model.toEntity());
        }

        // Check if streak continues (yesterday)
        final yesterday = today.subtract(const Duration(days: 1));
        if (lastRead == yesterday) {
          // Continue streak
          model.currentStreak++;
          if (model.currentStreak > model.longestStreak) {
            model.longestStreak = model.currentStreak;
          }
        } else {
          // Streak broken, start new
          model.currentStreak = 1;
        }
      } else {
        // First time
        model.currentStreak = 1;
        model.longestStreak = 1;
      }

      model.lastReadDate = today;
      if (!model.readingDates.contains(today)) {
        model.readingDates.add(today);
      }

      await isar.writeTxn(() async {
        await isar.readingStreakModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to record activity: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReadingStreak>> updateStreak(ReadingStreak streak) async {
    try {
      final model = await isar.readingStreakModels.where().findFirst();
      
      if (model == null) {
        final newModel = ReadingStreakModel.fromEntity(streak);
        await isar.writeTxn(() async {
          await isar.readingStreakModels.put(newModel);
        });
        return Right(streak);
      }

      final updatedModel = ReadingStreakModel.fromEntity(streak)..id = model.id;
      await isar.writeTxn(() async {
        await isar.readingStreakModels.put(updatedModel);
      });

      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to update streak: ${e.toString()}'));
    }
  }
}

