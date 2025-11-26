import 'package:equatable/equatable.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class InitializePlayerEvent extends PlayerEvent {
  final String audiobookId;
  final String audioUrl;
  final Duration? startPosition;

  const InitializePlayerEvent({
    required this.audiobookId,
    required this.audioUrl,
    this.startPosition,
  });

  @override
  List<Object?> get props => [audiobookId, audioUrl, startPosition];
}

class PlayEvent extends PlayerEvent {
  const PlayEvent();
}

class PauseEvent extends PlayerEvent {
  const PauseEvent();
}

class SeekEvent extends PlayerEvent {
  final Duration position;

  const SeekEvent(this.position);

  @override
  List<Object?> get props => [position];
}

class StopEvent extends PlayerEvent {
  const StopEvent();
}

class UpdatePlaybackStateEvent extends PlayerEvent {
  final bool isPlaying;
  final Duration position;
  final Duration? duration;

  const UpdatePlaybackStateEvent({
    required this.isPlaying,
    required this.position,
    this.duration,
  });

  @override
  List<Object?> get props => [isPlaying, position, duration];
}

class SetSpeedEvent extends PlayerEvent {
  final double speed;

  const SetSpeedEvent(this.speed);

  @override
  List<Object?> get props => [speed];
}

class SetSleepTimerEvent extends PlayerEvent {
  final int minutes;

  const SetSleepTimerEvent(this.minutes);

  @override
  List<Object?> get props => [minutes];
}

class CancelSleepTimerEvent extends PlayerEvent {
  const CancelSleepTimerEvent();
}

class NextChapterEvent extends PlayerEvent {
  const NextChapterEvent();
}

class PreviousChapterEvent extends PlayerEvent {
  const PreviousChapterEvent();
}
