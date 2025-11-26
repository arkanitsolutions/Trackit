import 'package:isar/isar.dart';
import '../../domain/entities/reading_progress.dart';

part 'reading_progress_model.g.dart';

@collection
class ReadingProgressModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String progressId; // UUID

  @Index()
  late String mediaId;

  late String position;

  late double progressPercentage;

  @Index()
  late DateTime lastUpdated;

  /// Convert from domain entity to model
  static ReadingProgressModel fromEntity(ReadingProgress entity) {
    return ReadingProgressModel()
      ..progressId = entity.id
      ..mediaId = entity.mediaId
      ..position = entity.position
      ..progressPercentage = entity.progressPercentage
      ..lastUpdated = entity.lastUpdated;
  }

  /// Convert from model to domain entity
  ReadingProgress toEntity() {
    return ReadingProgress(
      id: progressId,
      mediaId: mediaId,
      position: position,
      progressPercentage: progressPercentage,
      lastUpdated: lastUpdated,
    );
  }
}

