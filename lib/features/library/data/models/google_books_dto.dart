import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/book.dart';
import 'package:uuid/uuid.dart';

part 'google_books_dto.g.dart';

@JsonSerializable()
class GoogleBooksResponse {
  final List<GoogleBookItem>? items;

  GoogleBooksResponse({this.items});

  factory GoogleBooksResponse.fromJson(Map<String, dynamic> json) =>
      _$GoogleBooksResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleBooksResponseToJson(this);
}

@JsonSerializable()
class GoogleBookItem {
  final String? id;
  final VolumeInfo? volumeInfo;

  GoogleBookItem({this.id, this.volumeInfo});

  factory GoogleBookItem.fromJson(Map<String, dynamic> json) =>
      _$GoogleBookItemFromJson(json);

  Map<String, dynamic> toJson() => _$GoogleBookItemToJson(this);

  Book toEntity() {
    const uuid = Uuid();
    return Book(
      id: uuid.v4(),
      title: volumeInfo?.title ?? 'Unknown Title',
      coverUrl: volumeInfo?.imageLinks?.thumbnail,
      description: volumeInfo?.description,
      addedDate: DateTime.now(),
      status: 'todo',
      author: volumeInfo?.authors?.isNotEmpty == true
          ? volumeInfo!.authors!.join(', ')
          : null,
      isbn: volumeInfo?.industryIdentifiers?.isNotEmpty == true
          ? volumeInfo!.industryIdentifiers!.first.identifier
          : null,
      pageCount: volumeInfo?.pageCount,
      publisher: volumeInfo?.publisher,
      publishedDate: volumeInfo?.publishedDate != null
          ? DateTime.tryParse(volumeInfo!.publishedDate!)
          : null,
      language: volumeInfo?.language,
      categories: volumeInfo?.categories ?? [],
    );
  }
}

@JsonSerializable()
class VolumeInfo {
  final String? title;
  final List<String>? authors;
  final String? publisher;
  final String? publishedDate;
  final String? description;
  final List<IndustryIdentifier>? industryIdentifiers;
  final int? pageCount;
  final List<String>? categories;
  final ImageLinks? imageLinks;
  final String? language;

  VolumeInfo({
    this.title,
    this.authors,
    this.publisher,
    this.publishedDate,
    this.description,
    this.industryIdentifiers,
    this.pageCount,
    this.categories,
    this.imageLinks,
    this.language,
  });

  factory VolumeInfo.fromJson(Map<String, dynamic> json) =>
      _$VolumeInfoFromJson(json);

  Map<String, dynamic> toJson() => _$VolumeInfoToJson(this);
}

@JsonSerializable()
class IndustryIdentifier {
  final String? type;
  final String? identifier;

  IndustryIdentifier({this.type, this.identifier});

  factory IndustryIdentifier.fromJson(Map<String, dynamic> json) =>
      _$IndustryIdentifierFromJson(json);

  Map<String, dynamic> toJson() => _$IndustryIdentifierToJson(this);
}

@JsonSerializable()
class ImageLinks {
  final String? thumbnail;
  final String? smallThumbnail;

  ImageLinks({this.thumbnail, this.smallThumbnail});

  factory ImageLinks.fromJson(Map<String, dynamic> json) =>
      _$ImageLinksFromJson(json);

  Map<String, dynamic> toJson() => _$ImageLinksToJson(this);
}

