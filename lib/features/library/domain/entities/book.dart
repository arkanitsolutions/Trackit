import 'media_item.dart';

class Book extends MediaItem {
  final String? author;
  final String? isbn;
  final int? pageCount;
  final String? publisher;
  final DateTime? publishedDate;
  final String? language;
  final List<String> categories;
  final String? filePath; // Path to EPUB file if downloaded

  const Book({
    required super.id,
    required super.title,
    super.coverUrl,
    super.description,
    required super.addedDate,
    super.lastAccessedDate,
    required super.status,
    super.rating,
    super.tags,
    this.author,
    this.isbn,
    this.pageCount,
    this.publisher,
    this.publishedDate,
    this.language,
    this.categories = const [],
    this.filePath,
  }) : super(type: 'book');

  @override
  Book copyWith({
    String? id,
    String? title,
    String? coverUrl,
    String? type,
    String? description,
    DateTime? addedDate,
    DateTime? lastAccessedDate,
    String? status,
    double? rating,
    List<String>? tags,
    String? author,
    String? isbn,
    int? pageCount,
    String? publisher,
    DateTime? publishedDate,
    String? language,
    List<String>? categories,
    String? filePath,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      addedDate: addedDate ?? this.addedDate,
      lastAccessedDate: lastAccessedDate ?? this.lastAccessedDate,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      pageCount: pageCount ?? this.pageCount,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      language: language ?? this.language,
      categories: categories ?? this.categories,
      filePath: filePath ?? this.filePath,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        author,
        isbn,
        pageCount,
        publisher,
        publishedDate,
        language,
        categories,
        filePath,
      ];
}

