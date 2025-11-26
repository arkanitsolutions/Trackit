import 'package:equatable/equatable.dart';

class ReadingProgress extends Equatable {
  final String id;
  final String mediaId;
  final String position; // Can be "page 5", "CFI string", or "seconds"
  final double progressPercentage; // 0.0 to 1.0
  final DateTime lastUpdated;

  const ReadingProgress({
    required this.id,
    required this.mediaId,
    required this.position,
    required this.progressPercentage,
    required this.lastUpdated,
  });

  ReadingProgress copyWith({
    String? id,
    String? mediaId,
    String? position,
    double? progressPercentage,
    DateTime? lastUpdated,
  }) {
    return ReadingProgress(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mediaId,
        position,
        progressPercentage,
        lastUpdated,
      ];
}

