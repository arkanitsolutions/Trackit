import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_session.dart';
import '../repositories/i_reading_session_repository.dart';

@injectable
class EndSessionUseCase {
  final IReadingSessionRepository repository;

  EndSessionUseCase(this.repository);

  Future<Either<Failure, ReadingSession>> call(String sessionId, int pagesRead) {
    return repository.endSession(sessionId, pagesRead);
  }
}

