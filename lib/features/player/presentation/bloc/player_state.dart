import 'package:equatable/equatable.dart';

class PlayerState extends Equatable {
  final String? audiobookId;
  final bool isPlaying;
  final Duration position;
  final Duration? duration;
  final bool isLoading;
  final String? error;
  final double playbackSpeed;
  final bool hasSleepTimer;
  final int currentChapterIndex;
  final int totalChapters;

  const PlayerState({
    this.audiobookId,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration,
    this.isLoading = false,
    this.error,
    this.playbackSpeed = 1.0,
    this.hasSleepTimer = false,
    this.currentChapterIndex = 0,
    this.totalChapters = 1,
  });

  double get progress {
    if (duration == null || duration!.inSeconds == 0) return 0.0;
    return position.inSeconds / duration!.inSeconds;
  }

  bool get hasMultipleChapters => totalChapters > 1;

  PlayerState copyWith({
    String? audiobookId,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? isLoading,
    String? error,
    double? playbackSpeed,
    bool? hasSleepTimer,
    int? currentChapterIndex,
    int? totalChapters,
  }) {
    return PlayerState(
      audiobookId: audiobookId ?? this.audiobookId,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      hasSleepTimer: hasSleepTimer ?? this.hasSleepTimer,
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      totalChapters: totalChapters ?? this.totalChapters,
    );
  }

  @override
  List<Object?> get props => [
        audiobookId,
        isPlaying,
        position,
        duration,
        isLoading,
        error,
        playbackSpeed,
        hasSleepTimer,
        currentChapterIndex,
        totalChapters,
      ];
}


