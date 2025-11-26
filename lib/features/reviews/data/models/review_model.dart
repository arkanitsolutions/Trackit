import 'package:isar/isar.dart';
import '../../domain/entities/review.dart';

part 'review_model.g.dart';

@collection
class ReviewModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String reviewId; // UUID

  @Index()
  late String mediaId;

  late String mediaTitle;

  late String mediaType;

  late double rating;

  String? reviewText;

  @Index()
  late DateTime createdAt;

  DateTime? updatedAt;

  List<String> tags = [];

  late bool isSpoiler;

  late bool isPublic;

  /// Convert from domain entity to model
  static ReviewModel fromEntity(Review entity) {
    return ReviewModel()
      ..reviewId = entity.id
      ..mediaId = entity.mediaId
      ..mediaTitle = entity.mediaTitle
      ..mediaType = entity.mediaType
      ..rating = entity.rating
      ..reviewText = entity.reviewText
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt
      ..tags = entity.tags
      ..isSpoiler = entity.isSpoiler
      ..isPublic = entity.isPublic;
  }

  /// Convert from model to domain entity
  Review toEntity() {
    return Review(
      id: reviewId,
      mediaId: mediaId,
      mediaTitle: mediaTitle,
      mediaType: mediaType,
      rating: rating,
      reviewText: reviewText,
      createdAt: createdAt,
      updatedAt: updatedAt,
      tags: tags,
      isSpoiler: isSpoiler,
      isPublic: isPublic,
    );
  }
}

