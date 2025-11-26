import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_challenge.dart';
import '../repositories/i_challenge_repository.dart';

@injectable
class UpdateChallengeUseCase {
  final IChallengeRepository _repository;

  UpdateChallengeUseCase(this._repository);

  Future<Either<Failure, Unit>> call(ReadingChallenge challenge) async {
    return await _repository.updateChallenge(challenge);
  }
}

