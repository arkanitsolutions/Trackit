import 'package:isar/isar.dart';
import '../../domain/entities/reading_challenge.dart';

part 'reading_challenge_model.g.dart';

@collection
class ReadingChallengeModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String challengeId;

  late String title;
  late String description;
  late int targetCount;
  late int currentCount;
  late DateTime startDate;
  late DateTime endDate;
  
  @Enumerated(EnumType.name)
  late ChallengeTypeModel type;
  
  late bool isCompleted;
  DateTime? completedDate;
  late List<String> completedBookIds;

  ReadingChallengeModel();

  factory ReadingChallengeModel.fromEntity(ReadingChallenge challenge) {
    return ReadingChallengeModel()
      ..challengeId = challenge.id
      ..title = challenge.title
      ..description = challenge.description
      ..targetCount = challenge.targetCount
      ..currentCount = challenge.currentCount
      ..startDate = challenge.startDate
      ..endDate = challenge.endDate
      ..type = _challengeTypeToModel(challenge.type)
      ..isCompleted = challenge.isCompleted
      ..completedDate = challenge.completedDate
      ..completedBookIds = challenge.completedBookIds;
  }

  ReadingChallenge toEntity() {
    return ReadingChallenge(
      id: challengeId,
      title: title,
      description: description,
      targetCount: targetCount,
      currentCount: currentCount,
      startDate: startDate,
      endDate: endDate,
      type: _modelToChallengeType(type),
      isCompleted: isCompleted,
      completedDate: completedDate,
      completedBookIds: completedBookIds,
    );
  }

  static ChallengeTypeModel _challengeTypeToModel(ChallengeType type) {
    switch (type) {
      case ChallengeType.yearly:
        return ChallengeTypeModel.yearly;
      case ChallengeType.monthly:
        return ChallengeTypeModel.monthly;
      case ChallengeType.custom:
        return ChallengeTypeModel.custom;
    }
  }

  static ChallengeType _modelToChallengeType(ChallengeTypeModel type) {
    switch (type) {
      case ChallengeTypeModel.yearly:
        return ChallengeType.yearly;
      case ChallengeTypeModel.monthly:
        return ChallengeType.monthly;
      case ChallengeTypeModel.custom:
        return ChallengeType.custom;
    }
  }
}

enum ChallengeTypeModel {
  yearly,
  monthly,
  custom,
}

