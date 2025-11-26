import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_session.dart';
import '../repositories/i_reading_session_repository.dart';

@injectable
class StartSessionUseCase {
  final IReadingSessionRepository repository;

  StartSessionUseCase(this.repository);

  Future<Either<Failure, ReadingSession>> call(String mediaId, String mediaTitle) {
    return repository.startSession(mediaId, mediaTitle);
  }
}

