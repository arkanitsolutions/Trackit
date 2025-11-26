import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_session.dart';
import '../repositories/i_reading_session_repository.dart';

@injectable
class GetActiveSessionUseCase {
  final IReadingSessionRepository repository;

  GetActiveSessionUseCase(this.repository);

  Future<Either<Failure, ReadingSession?>> call() {
    return repository.getActiveSession();
  }
}

