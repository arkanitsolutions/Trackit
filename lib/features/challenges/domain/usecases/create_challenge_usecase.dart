import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_challenge.dart';
import '../repositories/i_challenge_repository.dart';

@injectable
class CreateChallengeUseCase {
  final IChallengeRepository _repository;

  CreateChallengeUseCase(this._repository);

  Future<Either<Failure, Unit>> call(ReadingChallenge challenge) async {
    return await _repository.createChallenge(challenge);
  }
}

