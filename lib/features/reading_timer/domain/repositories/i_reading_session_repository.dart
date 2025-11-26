import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_session.dart';

abstract class IReadingSessionRepository {
  Future<Either<Failure, ReadingSession>> startSession(String mediaId, String mediaTitle);
  Future<Either<Failure, ReadingSession>> endSession(String sessionId, int pagesRead);
  Future<Either<Failure, List<ReadingSession>>> getAllSessions();
  Future<Either<Failure, List<ReadingSession>>> getSessionsByMediaId(String mediaId);
  Future<Either<Failure, ReadingSession?>> getActiveSession();
  Future<Either<Failure, Map<String, int>>> getTotalReadingTime();
}

