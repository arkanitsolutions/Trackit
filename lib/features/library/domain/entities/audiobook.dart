import 'media_item.dart';

class AudioBook extends MediaItem {
  final String? author;
  final String? narrator;
  final int? durationSeconds;
  final String? publisher;
  final DateTime? publishedDate;
  final String? language;
  final List<String> categories;
  final String? filePath; // Path to audio file if downloaded (single file)
  final List<String> filePaths; // Paths to multiple audio files (for multi-file audiobooks)
  final String? fileUrl; // URL to stream from
  final int currentChapterIndex; // Current chapter/file being played

  const AudioBook({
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
    this.narrator,
    this.durationSeconds,
    this.publisher,
    this.publishedDate,
    this.language,
    this.categories = const [],
    this.filePath,
    this.filePaths = const [],
    this.fileUrl,
    this.currentChapterIndex = 0,
  }) : super(type: 'audiobook');

  /// Check if this is a multi-file audiobook
  bool get isMultiFile => filePaths.isNotEmpty;

  /// Get the current file path (either from filePath or filePaths)
  String? get currentFilePath {
    if (isMultiFile && currentChapterIndex < filePaths.length) {
      return filePaths[currentChapterIndex];
    }
    return filePath;
  }

  /// Get total number of chapters/files
  int get totalChapters => isMultiFile ? filePaths.length : 1;

  @override
  AudioBook copyWith({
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
    String? narrator,
    int? durationSeconds,
    String? publisher,
    DateTime? publishedDate,
    String? language,
    List<String>? categories,
    String? filePath,
    List<String>? filePaths,
    String? fileUrl,
    int? currentChapterIndex,
  }) {
    return AudioBook(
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
      narrator: narrator ?? this.narrator,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      publisher: publisher ?? this.publisher,
      publishedDate: publishedDate ?? this.publishedDate,
      language: language ?? this.language,
      categories: categories ?? this.categories,
      filePath: filePath ?? this.filePath,
      filePaths: filePaths ?? this.filePaths,
      fileUrl: fileUrl ?? this.fileUrl,
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
    );
  }

  @override
  List<Object?> get props => [
        ...super.props,
        author,
        narrator,
        durationSeconds,
        publisher,
        publishedDate,
        language,
        categories,
        filePath,
        filePaths,
        fileUrl,
        currentChapterIndex,
      ];
}

