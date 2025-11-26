import 'package:equatable/equatable.dart';

/// Entity representing a quote or highlight from a book
class Quote extends Equatable {
  final String id;
  final String mediaId;
  final String mediaTitle;
  final String text;
  final String? note;
  final String? pageNumber;
  final String? chapter;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final List<String> tags;
  final bool isFavorite;
  final String? color; // Highlight color

  const Quote({
    required this.id,
    required this.mediaId,
    required this.mediaTitle,
    required this.text,
    this.note,
    this.pageNumber,
    this.chapter,
    required this.createdAt,
    this.updatedAt,
    this.tags = const [],
    this.isFavorite = false,
    this.color,
  });

  Quote copyWith({
    String? id,
    String? mediaId,
    String? mediaTitle,
    String? text,
    String? note,
    String? pageNumber,
    String? chapter,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavorite,
    String? color,
  }) {
    return Quote(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      mediaTitle: mediaTitle ?? this.mediaTitle,
      text: text ?? this.text,
      note: note ?? this.note,
      pageNumber: pageNumber ?? this.pageNumber,
      chapter: chapter ?? this.chapter,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      color: color ?? this.color,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mediaId,
        mediaTitle,
        text,
        note,
        pageNumber,
        chapter,
        createdAt,
        updatedAt,
        tags,
        isFavorite,
        color,
      ];
}

