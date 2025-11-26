import 'dart:io';
import 'package:epub_parser/epub_parser.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Service for extracting metadata from EPUB files
@lazySingleton
class EpubMetadataService {
  /// Extract metadata from an EPUB file
  Future<EpubMetadata?> extractMetadata(File epubFile) async {
    try {
      debugPrint('Extracting metadata from: ${epubFile.path}');
      
      // Read EPUB file
      final bytes = await epubFile.readAsBytes();
      
      // Parse EPUB
      final epubBook = await EpubReader.readBook(bytes);
      
      // Extract metadata from Schema
      final metadata = epubBook.Schema?.Package?.Metadata;
      final title = metadata?.Titles?.isNotEmpty == true
          ? metadata!.Titles!.first
          : _extractTitleFromFilename(epubFile.path);
      final author = metadata?.Creators?.isNotEmpty == true
          ? metadata!.Creators!.first.Creator ?? 'Unknown Author'
          : 'Unknown Author';
      final description = metadata?.Description;

      // Extract cover image
      String? coverImagePath;
      if (epubBook.CoverImage != null) {
        coverImagePath = await _saveCoverImage(
          epubBook.CoverImage!,
          epubFile.path,
        );
      }

      // Extract additional metadata
      final publisher = metadata?.Publishers?.isNotEmpty == true
          ? metadata!.Publishers!.first
          : null;
      final language = metadata?.Languages?.isNotEmpty == true
          ? metadata!.Languages!.first
          : null;
      final isbn = _extractIsbn(epubBook);
      
      debugPrint('Metadata extracted successfully:');
      debugPrint('  Title: $title');
      debugPrint('  Author: $author');
      debugPrint('  Publisher: $publisher');
      debugPrint('  Language: $language');
      debugPrint('  ISBN: $isbn');
      debugPrint('  Cover: $coverImagePath');
      
      return EpubMetadata(
        title: title,
        author: author,
        description: description,
        coverImagePath: coverImagePath,
        publisher: publisher,
        language: language,
        isbn: isbn,
      );
    } catch (e) {
      debugPrint('Error extracting EPUB metadata: $e');
      return null;
    }
  }
  
  /// Save cover image to app directory
  Future<String?> _saveCoverImage(Uint8List imageBytes, String epubPath) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final coversDir = Directory('${appDir.path}/covers');
      
      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }
      
      // Generate unique filename based on EPUB filename
      final epubFilename = epubPath.split('/').last.replaceAll('.epub', '');
      final coverFilename = '${epubFilename}_cover.jpg';
      final coverPath = '${coversDir.path}/$coverFilename';
      
      // Save image
      final coverFile = File(coverPath);
      await coverFile.writeAsBytes(imageBytes);
      
      debugPrint('Cover image saved to: $coverPath');
      return coverPath;
    } catch (e) {
      debugPrint('Error saving cover image: $e');
      return null;
    }
  }
  
  /// Extract title from filename if not available in metadata
  String _extractTitleFromFilename(String filePath) {
    final filename = filePath.split('/').last;
    final titleWithoutExtension = filename.replaceAll('.epub', '');
    
    // Replace underscores and hyphens with spaces
    final cleanTitle = titleWithoutExtension
        .replaceAll('_', ' ')
        .replaceAll('-', ' ');
    
    // Capitalize first letter of each word
    return cleanTitle.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }
  
  /// Extract ISBN from EPUB metadata
  String? _extractIsbn(EpubBook book) {
    try {
      // Try to find ISBN in identifiers
      final identifiers = book.Schema?.Package?.Metadata?.Identifiers;
      if (identifiers != null) {
        for (final identifier in identifiers) {
          final id = identifier.Identifier;
          if (id != null && (id.contains('ISBN') || id.contains('isbn'))) {
            // Extract just the ISBN number
            return id.replaceAll(RegExp(r'[^0-9X]'), '');
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('Error extracting ISBN: $e');
      return null;
    }
  }
}

/// EPUB metadata model
class EpubMetadata {
  final String title;
  final String author;
  final String? description;
  final String? coverImagePath;
  final String? publisher;
  final String? language;
  final String? isbn;
  
  EpubMetadata({
    required this.title,
    required this.author,
    this.description,
    this.coverImagePath,
    this.publisher,
    this.language,
    this.isbn,
  });
}

