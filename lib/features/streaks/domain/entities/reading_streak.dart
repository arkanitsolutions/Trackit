import 'package:equatable/equatable.dart';

/// Entity representing reading streak data
class ReadingStreak extends Equatable {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastReadDate;
  final List<DateTime> readingDates;

  const ReadingStreak({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastReadDate,
    this.readingDates = const [],
  });

  ReadingStreak copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastReadDate,
    List<DateTime>? readingDates,
  }) {
    return ReadingStreak(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastReadDate: lastReadDate ?? this.lastReadDate,
      readingDates: readingDates ?? this.readingDates,
    );
  }

  bool get isActive => currentStreak > 0;

  bool hasReadToday() {
    if (lastReadDate == null) return false;
    final now = DateTime.now();
    return lastReadDate!.year == now.year &&
        lastReadDate!.month == now.month &&
        lastReadDate!.day == now.day;
  }

  @override
  List<Object?> get props => [
        currentStreak,
        longestStreak,
        lastReadDate,
        readingDates,
      ];
}

