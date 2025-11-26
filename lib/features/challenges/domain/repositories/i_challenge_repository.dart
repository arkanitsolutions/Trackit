import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_challenge.dart';

abstract class IChallengeRepository {
  Future<Either<Failure, List<ReadingChallenge>>> getAllChallenges();
  Future<Either<Failure, ReadingChallenge>> getChallengeById(String id);
  Future<Either<Failure, List<ReadingChallenge>>> getActiveChallenges();
  Future<Either<Failure, Unit>> createChallenge(ReadingChallenge challenge);
  Future<Either<Failure, Unit>> updateChallenge(ReadingChallenge challenge);
  Future<Either<Failure, Unit>> deleteChallenge(String id);
  Future<Either<Failure, Unit>> addBookToChallenge(String challengeId, String bookId);
  Future<Either<Failure, Unit>> removeBookFromChallenge(String challengeId, String bookId);
}

