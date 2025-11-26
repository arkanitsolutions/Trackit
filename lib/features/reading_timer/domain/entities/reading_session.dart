import 'package:equatable/equatable.dart';

/// Entity representing a reading session
class ReadingSession extends Equatable {
  final String id;
  final String mediaId;
  final String mediaTitle;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final int pagesRead;

  const ReadingSession({
    required this.id,
    required this.mediaId,
    required this.mediaTitle,
    required this.startTime,
    this.endTime,
    this.durationSeconds = 0,
    this.pagesRead = 0,
  });

  ReadingSession copyWith({
    String? id,
    String? mediaId,
    String? mediaTitle,
    DateTime? startTime,
    DateTime? endTime,
    int? durationSeconds,
    int? pagesRead,
  }) {
    return ReadingSession(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      mediaTitle: mediaTitle ?? this.mediaTitle,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      pagesRead: pagesRead ?? this.pagesRead,
    );
  }

  bool get isActive => endTime == null;

  String get formattedDuration {
    final hours = durationSeconds ~/ 3600;
    final minutes = (durationSeconds % 3600) ~/ 60;
    final seconds = durationSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  List<Object?> get props => [
        id,
        mediaId,
        mediaTitle,
        startTime,
        endTime,
        durationSeconds,
        pagesRead,
      ];
}

