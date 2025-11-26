import 'package:equatable/equatable.dart';

class ReadingChallenge extends Equatable {
  final String id;
  final String title;
  final String description;
  final int targetCount; // Number of books to read
  final int currentCount; // Number of books read so far
  final DateTime startDate;
  final DateTime endDate;
  final ChallengeType type; // yearly, monthly, custom
  final bool isCompleted;
  final DateTime? completedDate;
  final List<String> completedBookIds; // IDs of books that count toward this challenge

  const ReadingChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    required this.currentCount,
    required this.startDate,
    required this.endDate,
    required this.type,
    this.isCompleted = false,
    this.completedDate,
    this.completedBookIds = const [],
  });

  double get progressPercentage {
    if (targetCount == 0) return 0.0;
    return (currentCount / targetCount * 100).clamp(0.0, 100.0);
  }

  int get remainingBooks => (targetCount - currentCount).clamp(0, targetCount);

  int get daysRemaining {
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate) && !isCompleted;
  }

  ReadingChallenge copyWith({
    String? id,
    String? title,
    String? description,
    int? targetCount,
    int? currentCount,
    DateTime? startDate,
    DateTime? endDate,
    ChallengeType? type,
    bool? isCompleted,
    DateTime? completedDate,
    List<String>? completedBookIds,
  }) {
    return ReadingChallenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      isCompleted: isCompleted ?? this.isCompleted,
      completedDate: completedDate ?? this.completedDate,
      completedBookIds: completedBookIds ?? this.completedBookIds,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        targetCount,
        currentCount,
        startDate,
        endDate,
        type,
        isCompleted,
        completedDate,
        completedBookIds,
      ];
}

enum ChallengeType {
  yearly,
  monthly,
  custom,
}

