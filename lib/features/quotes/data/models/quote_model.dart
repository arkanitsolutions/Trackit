import 'package:isar/isar.dart';
import '../../domain/entities/quote.dart';

part 'quote_model.g.dart';

@collection
class QuoteModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String quoteId; // UUID

  @Index()
  late String mediaId;

  late String mediaTitle;

  late String text;

  String? note;

  String? pageNumber;

  String? chapter;

  @Index()
  late DateTime createdAt;

  DateTime? updatedAt;

  List<String> tags = [];

  late bool isFavorite;

  String? color;

  // Convert from entity
  static QuoteModel fromEntity(Quote quote) {
    return QuoteModel()
      ..quoteId = quote.id
      ..mediaId = quote.mediaId
      ..mediaTitle = quote.mediaTitle
      ..text = quote.text
      ..note = quote.note
      ..pageNumber = quote.pageNumber
      ..chapter = quote.chapter
      ..createdAt = quote.createdAt
      ..updatedAt = quote.updatedAt
      ..tags = quote.tags
      ..isFavorite = quote.isFavorite
      ..color = quote.color;
  }

  // Convert to entity
  Quote toEntity() {
    return Quote(
      id: quoteId,
      mediaId: mediaId,
      mediaTitle: mediaTitle,
      text: text,
      note: note,
      pageNumber: pageNumber,
      chapter: chapter,
      createdAt: createdAt,
      updatedAt: updatedAt,
      tags: tags,
      isFavorite: isFavorite,
      color: color,
    );
  }
}

