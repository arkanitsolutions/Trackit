import 'package:isar/isar.dart';
import '../../domain/entities/reading_session.dart';

part 'reading_session_model.g.dart';

@collection
class ReadingSessionModel {
  ReadingSessionModel();

  Id id = Isar.autoIncrement;

  @Index()
  late String sessionId; // UUID

  late String mediaId;
  late String mediaTitle;

  @Index()
  late DateTime startTime;
  DateTime? endTime;
  late int durationSeconds;
  late int pagesRead;

  // Convert from entity
  factory ReadingSessionModel.fromEntity(ReadingSession session) {
    return ReadingSessionModel()
      ..sessionId = session.id
      ..mediaId = session.mediaId
      ..mediaTitle = session.mediaTitle
      ..startTime = session.startTime
      ..endTime = session.endTime
      ..durationSeconds = session.durationSeconds
      ..pagesRead = session.pagesRead;
  }

  // Convert to entity
  ReadingSession toEntity() {
    return ReadingSession(
      id: sessionId,
      mediaId: mediaId,
      mediaTitle: mediaTitle,
      startTime: startTime,
      endTime: endTime,
      durationSeconds: durationSeconds,
      pagesRead: pagesRead,
    );
  }
}

