import 'package:equatable/equatable.dart';
import '../../domain/entities/reading_challenge.dart';

abstract class ChallengesEvent extends Equatable {
  const ChallengesEvent();

  @override
  List<Object?> get props => [];
}

class LoadChallengesEvent extends ChallengesEvent {
  const LoadChallengesEvent();
}

class LoadActiveChallengesEvent extends ChallengesEvent {
  const LoadActiveChallengesEvent();
}

class CreateChallengeEvent extends ChallengesEvent {
  final ReadingChallenge challenge;

  const CreateChallengeEvent(this.challenge);

  @override
  List<Object?> get props => [challenge];
}

class UpdateChallengeEvent extends ChallengesEvent {
  final ReadingChallenge challenge;

  const UpdateChallengeEvent(this.challenge);

  @override
  List<Object?> get props => [challenge];
}

class DeleteChallengeEvent extends ChallengesEvent {
  final String challengeId;

  const DeleteChallengeEvent(this.challengeId);

  @override
  List<Object?> get props => [challengeId];
}

class AddBookToChallengeEvent extends ChallengesEvent {
  final String challengeId;
  final String bookId;

  const AddBookToChallengeEvent({
    required this.challengeId,
    required this.bookId,
  });

  @override
  List<Object?> get props => [challengeId, bookId];
}

