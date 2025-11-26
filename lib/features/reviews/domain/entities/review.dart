import 'package:equatable/equatable.dart';

class Review extends Equatable {
  final String id;
  final String mediaId;
  final String mediaTitle;
  final String mediaType; // 'book', 'movie', 'audiobook'
  final double rating;
  final String? reviewText;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> tags;
  final bool isSpoiler;
  final bool isPublic;

  const Review({
    required this.id,
    required this.mediaId,
    required this.mediaTitle,
    required this.mediaType,
    required this.rating,
    this.reviewText,
    required this.createdAt,
    this.updatedAt,
    this.tags = const [],
    this.isSpoiler = false,
    this.isPublic = false,
  });

  Review copyWith({
    String? id,
    String? mediaId,
    String? mediaTitle,
    String? mediaType,
    double? rating,
    String? reviewText,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isSpoiler,
    bool? isPublic,
  }) {
    return Review(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      mediaTitle: mediaTitle ?? this.mediaTitle,
      mediaType: mediaType ?? this.mediaType,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isSpoiler: isSpoiler ?? this.isSpoiler,
      isPublic: isPublic ?? this.isPublic,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mediaId,
        mediaTitle,
        mediaType,
        rating,
        reviewText,
        createdAt,
        updatedAt,
        tags,
        isSpoiler,
        isPublic,
      ];
}

