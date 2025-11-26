import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/reading_challenge.dart';
import '../../domain/repositories/i_challenge_repository.dart';
import '../models/reading_challenge_model.dart';

@LazySingleton(as: IChallengeRepository)
class ChallengeRepository implements IChallengeRepository {
  final Isar _isar;

  ChallengeRepository(this._isar);

  @override
  Future<Either<Failure, List<ReadingChallenge>>> getAllChallenges() async {
    try {
      final models = await _isar.readingChallengeModels.where().findAll();
      final challenges = models.map((model) => model.toEntity()).toList();
      return Right(challenges);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ReadingChallenge>> getChallengeById(String id) async {
    try {
      final model = await _isar.readingChallengeModels
          .filter()
          .challengeIdEqualTo(id)
          .findFirst();
      
      if (model == null) {
        return const Left(DatabaseFailure(message: 'Challenge not found'));
      }
      
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ReadingChallenge>>> getActiveChallenges() async {
    try {
      final now = DateTime.now();
      final models = await _isar.readingChallengeModels
          .filter()
          .isCompletedEqualTo(false)
          .findAll();
      
      final activeChallenges = models
          .map((model) => model.toEntity())
          .where((challenge) => 
              challenge.startDate.isBefore(now) && 
              challenge.endDate.isAfter(now))
          .toList();
      
      return Right(activeChallenges);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createChallenge(ReadingChallenge challenge) async {
    try {
      await _isar.writeTxn(() async {
        final model = ReadingChallengeModel.fromEntity(challenge);
        await _isar.readingChallengeModels.put(model);
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateChallenge(ReadingChallenge challenge) async {
    try {
      await _isar.writeTxn(() async {
        final existingModel = await _isar.readingChallengeModels
            .filter()
            .challengeIdEqualTo(challenge.id)
            .findFirst();
        
        if (existingModel != null) {
          final updatedModel = ReadingChallengeModel.fromEntity(challenge)
            ..id = existingModel.id;
          await _isar.readingChallengeModels.put(updatedModel);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteChallenge(String id) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.readingChallengeModels
            .filter()
            .challengeIdEqualTo(id)
            .findFirst();
        
        if (model != null) {
          await _isar.readingChallengeModels.delete(model.id);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addBookToChallenge(String challengeId, String bookId) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.readingChallengeModels
            .filter()
            .challengeIdEqualTo(challengeId)
            .findFirst();
        
        if (model != null) {
          if (!model.completedBookIds.contains(bookId)) {
            model.completedBookIds = [...model.completedBookIds, bookId];
            model.currentCount = model.completedBookIds.length;
            
            // Check if challenge is completed
            if (model.currentCount >= model.targetCount) {
              model.isCompleted = true;
              model.completedDate = DateTime.now();
            }
            
            await _isar.readingChallengeModels.put(model);
          }
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeBookFromChallenge(String challengeId, String bookId) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.readingChallengeModels
            .filter()
            .challengeIdEqualTo(challengeId)
            .findFirst();
        
        if (model != null) {
          model.completedBookIds = model.completedBookIds.where((id) => id != bookId).toList();
          model.currentCount = model.completedBookIds.length;
          
          // Unmark as completed if count drops below target
          if (model.currentCount < model.targetCount) {
            model.isCompleted = false;
            model.completedDate = null;
          }
          
          await _isar.readingChallengeModels.put(model);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }
}

