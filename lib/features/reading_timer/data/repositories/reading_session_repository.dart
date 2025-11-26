import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/reading_session.dart';
import '../../domain/repositories/i_reading_session_repository.dart';
import '../models/reading_session_model.dart';

@LazySingleton(as: IReadingSessionRepository)
class ReadingSessionRepository implements IReadingSessionRepository {
  final Isar isar;

  ReadingSessionRepository(this.isar);

  @override
  Future<Either<Failure, ReadingSession>> startSession(String mediaId, String mediaTitle) async {
    try {
      // Check if there's already an active session
      final activeSession = await isar.readingSessionModels
          .filter()
          .endTimeIsNull()
          .findFirst();

      if (activeSession != null) {
        return const Left(ValidationFailure('There is already an active reading session'));
      }

      final session = ReadingSession(
        id: const Uuid().v4(),
        mediaId: mediaId,
        mediaTitle: mediaTitle,
        startTime: DateTime.now(),
      );

      final model = ReadingSessionModel.fromEntity(session);
      await isar.writeTxn(() async {
        await isar.readingSessionModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to start session: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReadingSession>> endSession(String sessionId, int pagesRead) async {
    try {
      final model = await isar.readingSessionModels
          .filter()
          .sessionIdEqualTo(sessionId)
          .findFirst();

      if (model == null) {
        return const Left(NotFoundFailure('Session not found'));
      }

      if (model.endTime != null) {
        return const Left(ValidationFailure('Session already ended'));
      }

      final endTime = DateTime.now();
      final duration = endTime.difference(model.startTime).inSeconds;

      model.endTime = endTime;
      model.durationSeconds = duration;
      model.pagesRead = pagesRead;

      await isar.writeTxn(() async {
        await isar.readingSessionModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to end session: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<ReadingSession>>> getAllSessions() async {
    try {
      final models = await isar.readingSessionModels
          .where()
          .sortByStartTimeDesc()
          .findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get sessions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<ReadingSession>>> getSessionsByMediaId(String mediaId) async {
    try {
      final models = await isar.readingSessionModels
          .filter()
          .mediaIdEqualTo(mediaId)
          .sortByStartTimeDesc()
          .findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get sessions: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ReadingSession?>> getActiveSession() async {
    try {
      final model = await isar.readingSessionModels
          .filter()
          .endTimeIsNull()
          .findFirst();
      return Right(model?.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get active session: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, int>>> getTotalReadingTime() async {
    try {
      final sessions = await isar.readingSessionModels.where().findAll();
      
      int totalSeconds = 0;
      int totalPages = 0;
      
      for (final session in sessions) {
        totalSeconds += session.durationSeconds;
        totalPages += session.pagesRead;
      }

      return Right({
        'totalSeconds': totalSeconds,
        'totalPages': totalPages,
        'sessionCount': sessions.length,
      });
    } catch (e) {
      return Left(CacheFailure('Failed to get total reading time: ${e.toString()}'));
    }
  }
}

