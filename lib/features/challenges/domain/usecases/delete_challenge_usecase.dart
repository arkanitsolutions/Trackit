import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_challenge_repository.dart';

@injectable
class DeleteChallengeUseCase {
  final IChallengeRepository _repository;

  DeleteChallengeUseCase(this._repository);

  Future<Either<Failure, Unit>> call(String challengeId) async {
    return await _repository.deleteChallenge(challengeId);
  }
}

