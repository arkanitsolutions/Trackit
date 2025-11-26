import 'package:isar/isar.dart';
import '../../domain/entities/reading_streak.dart';

part 'reading_streak_model.g.dart';

@collection
class ReadingStreakModel {
  ReadingStreakModel();

  Id id = Isar.autoIncrement;

  late int currentStreak;
  late int longestStreak;
  DateTime? lastReadDate;
  List<DateTime> readingDates = [];

  // Convert from entity
  factory ReadingStreakModel.fromEntity(ReadingStreak streak) {
    return ReadingStreakModel()
      ..currentStreak = streak.currentStreak
      ..longestStreak = streak.longestStreak
      ..lastReadDate = streak.lastReadDate
      ..readingDates = streak.readingDates.toList();
  }

  // Convert to entity
  ReadingStreak toEntity() {
    return ReadingStreak(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastReadDate: lastReadDate,
      readingDates: readingDates,
    );
  }
}

