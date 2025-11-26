import 'package:equatable/equatable.dart';
import '../../domain/entities/reading_challenge.dart';

abstract class ChallengesState extends Equatable {
  const ChallengesState();

  @override
  List<Object?> get props => [];
}

class ChallengesInitial extends ChallengesState {
  const ChallengesInitial();
}

class ChallengesLoading extends ChallengesState {
  const ChallengesLoading();
}

class ChallengesLoaded extends ChallengesState {
  final List<ReadingChallenge> challenges;

  const ChallengesLoaded(this.challenges);

  @override
  List<Object?> get props => [challenges];
}

class ChallengesError extends ChallengesState {
  final String message;

  const ChallengesError(this.message);

  @override
  List<Object?> get props => [message];
}

class ChallengeCreated extends ChallengesState {
  const ChallengeCreated();
}

class ChallengeUpdated extends ChallengesState {
  const ChallengeUpdated();
}

class ChallengeDeleted extends ChallengesState {
  const ChallengeDeleted();
}

