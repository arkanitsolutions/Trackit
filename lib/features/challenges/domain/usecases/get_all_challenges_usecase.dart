import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_challenge.dart';
import '../repositories/i_challenge_repository.dart';

@injectable
class GetAllChallengesUseCase {
  final IChallengeRepository _repository;

  GetAllChallengesUseCase(this._repository);

  Future<Either<Failure, List<ReadingChallenge>>> call() async {
    return await _repository.getAllChallenges();
  }
}

