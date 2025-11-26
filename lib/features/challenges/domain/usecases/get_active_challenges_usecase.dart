import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_challenge.dart';
import '../repositories/i_challenge_repository.dart';

@injectable
class GetActiveChallengesUseCase {
  final IChallengeRepository _repository;

  GetActiveChallengesUseCase(this._repository);

  Future<Either<Failure, List<ReadingChallenge>>> call() async {
    return await _repository.getActiveChallenges();
  }
}

