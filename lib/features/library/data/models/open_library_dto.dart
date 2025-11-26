import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/book.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/constants.dart';

part 'open_library_dto.g.dart';

/// Open Library Search Response
/// Endpoint: https://openlibrary.org/search.json?q={query}
@JsonSerializable()
class OpenLibrarySearchResponse {
  @JsonKey(name: 'numFound')
  final int? numFound;
  
  @JsonKey(name: 'start')
  final int? start;
  
  @JsonKey(name: 'docs')
  final List<OpenLibraryDoc>? docs;

  OpenLibrarySearchResponse({
    this.numFound,
    this.start,
    this.docs,
  });

  factory OpenLibrarySearchResponse.fromJson(Map<String, dynamic> json) =>
      _$OpenLibrarySearchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibrarySearchResponseToJson(this);
}

/// Open Library Document (Search Result)
@JsonSerializable()
class OpenLibraryDoc {
  @JsonKey(name: 'key')
  final String? key; // e.g., "/works/OL45804W"
  
  @JsonKey(name: 'title')
  final String? title;
  
  @JsonKey(name: 'author_name')
  final List<String>? authorName;
  
  @JsonKey(name: 'author_key')
  final List<String>? authorKey;
  
  @JsonKey(name: 'first_publish_year')
  final int? firstPublishYear;
  
  @JsonKey(name: 'isbn')
  final List<String>? isbn;
  
  @JsonKey(name: 'cover_i')
  final int? coverId; // Cover ID for constructing image URL
  
  @JsonKey(name: 'publisher')
  final List<String>? publisher;
  
  @JsonKey(name: 'language')
  final List<String>? language;
  
  @JsonKey(name: 'number_of_pages_median')
  final int? numberOfPagesMedian;
  
  @JsonKey(name: 'subject')
  final List<String>? subject;
  
  @JsonKey(name: 'edition_count')
  final int? editionCount;

  OpenLibraryDoc({
    this.key,
    this.title,
    this.authorName,
    this.authorKey,
    this.firstPublishYear,
    this.isbn,
    this.coverId,
    this.publisher,
    this.language,
    this.numberOfPagesMedian,
    this.subject,
    this.editionCount,
  });

  factory OpenLibraryDoc.fromJson(Map<String, dynamic> json) =>
      _$OpenLibraryDocFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibraryDocToJson(this);

  /// Convert to Book entity
  Book toEntity() {
    const uuid = Uuid();
    
    // Construct cover URL from cover ID
    String? coverUrl;
    if (coverId != null) {
      coverUrl = '${AppConstants.openLibraryCoversUrl}/b/id/$coverId-L.jpg';
    }

    return Book(
      id: uuid.v4(),
      title: title ?? 'Unknown Title',
      coverUrl: coverUrl,
      description: null, // Search results don't include description
      addedDate: DateTime.now(),
      status: 'todo',
      author: authorName?.isNotEmpty == true ? authorName!.join(', ') : null,
      isbn: isbn?.isNotEmpty == true ? isbn!.first : null,
      pageCount: numberOfPagesMedian,
      publisher: publisher?.isNotEmpty == true ? publisher!.first : null,
      publishedDate: firstPublishYear != null
          ? DateTime(firstPublishYear!)
          : null,
      language: language?.isNotEmpty == true ? language!.first : null,
      categories: subject?.take(5).toList() ?? [],
    );
  }
}

/// Open Library Work Details
/// Endpoint: https://openlibrary.org/works/{work_id}.json
@JsonSerializable()
class OpenLibraryWork {
  @JsonKey(name: 'key')
  final String? key;
  
  @JsonKey(name: 'title')
  final String? title;
  
  @JsonKey(name: 'description')
  final dynamic description; // Can be String or Map with 'value' key
  
  @JsonKey(name: 'covers')
  final List<int>? covers;
  
  @JsonKey(name: 'authors')
  final List<OpenLibraryAuthorRef>? authors;
  
  @JsonKey(name: 'subjects')
  final List<String>? subjects;
  
  @JsonKey(name: 'first_publish_date')
  final String? firstPublishDate;

  OpenLibraryWork({
    this.key,
    this.title,
    this.description,
    this.covers,
    this.authors,
    this.subjects,
    this.firstPublishDate,
  });

  factory OpenLibraryWork.fromJson(Map<String, dynamic> json) =>
      _$OpenLibraryWorkFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibraryWorkToJson(this);
  
  /// Extract description text from dynamic field
  String? get descriptionText {
    if (description == null) return null;
    if (description is String) return description as String;
    if (description is Map) {
      return (description as Map)['value'] as String?;
    }
    return null;
  }
}

/// Open Library Author Reference
@JsonSerializable()
class OpenLibraryAuthorRef {
  @JsonKey(name: 'author')
  final OpenLibraryAuthorKey? author;

  OpenLibraryAuthorRef({this.author});

  factory OpenLibraryAuthorRef.fromJson(Map<String, dynamic> json) =>
      _$OpenLibraryAuthorRefFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibraryAuthorRefToJson(this);
}

/// Open Library Author Key
@JsonSerializable()
class OpenLibraryAuthorKey {
  @JsonKey(name: 'key')
  final String? key; // e.g., "/authors/OL34184A"

  OpenLibraryAuthorKey({this.key});

  factory OpenLibraryAuthorKey.fromJson(Map<String, dynamic> json) =>
      _$OpenLibraryAuthorKeyFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibraryAuthorKeyToJson(this);
}

/// Open Library Edition (ISBN lookup)
/// Endpoint: https://openlibrary.org/isbn/{isbn}.json
@JsonSerializable()
class OpenLibraryEdition {
  @JsonKey(name: 'key')
  final String? key;
  
  @JsonKey(name: 'title')
  final String? title;
  
  @JsonKey(name: 'authors')
  final List<OpenLibraryAuthorKey>? authors;
  
  @JsonKey(name: 'publishers')
  final List<String>? publishers;
  
  @JsonKey(name: 'publish_date')
  final String? publishDate;
  
  @JsonKey(name: 'isbn_10')
  final List<String>? isbn10;
  
  @JsonKey(name: 'isbn_13')
  final List<String>? isbn13;
  
  @JsonKey(name: 'number_of_pages')
  final int? numberOfPages;
  
  @JsonKey(name: 'covers')
  final List<int>? covers;
  
  @JsonKey(name: 'works')
  final List<OpenLibraryAuthorKey>? works; // References to work
  
  @JsonKey(name: 'subjects')
  final List<String>? subjects;
  
  @JsonKey(name: 'languages')
  final List<OpenLibraryAuthorKey>? languages;

  OpenLibraryEdition({
    this.key,
    this.title,
    this.authors,
    this.publishers,
    this.publishDate,
    this.isbn10,
    this.isbn13,
    this.numberOfPages,
    this.covers,
    this.works,
    this.subjects,
    this.languages,
  });

  factory OpenLibraryEdition.fromJson(Map<String, dynamic> json) =>
      _$OpenLibraryEditionFromJson(json);

  Map<String, dynamic> toJson() => _$OpenLibraryEditionToJson(this);

  /// Convert to Book entity
  Book toEntity() {
    const uuid = Uuid();
    
    // Construct cover URL from cover ID
    String? coverUrl;
    if (covers != null && covers!.isNotEmpty) {
      coverUrl = '${AppConstants.openLibraryCoversUrl}/b/id/${covers!.first}-L.jpg';
    }
    
    // Get ISBN (prefer ISBN-13)
    String? isbn;
    if (isbn13 != null && isbn13!.isNotEmpty) {
      isbn = isbn13!.first;
    } else if (isbn10 != null && isbn10!.isNotEmpty) {
      isbn = isbn10!.first;
    }

    return Book(
      id: uuid.v4(),
      title: title ?? 'Unknown Title',
      coverUrl: coverUrl,
      description: null, // Edition doesn't include description, need to fetch work
      addedDate: DateTime.now(),
      status: 'todo',
      author: null, // Need to fetch author details separately
      isbn: isbn,
      pageCount: numberOfPages,
      publisher: publishers?.isNotEmpty == true ? publishers!.first : null,
      publishedDate: publishDate != null ? DateTime.tryParse(publishDate!) : null,
      language: null, // Language is a reference, need to fetch separately
      categories: subjects?.take(5).toList() ?? [],
    );
  }
}

