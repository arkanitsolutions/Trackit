import 'dart:io';
import 'package:audiotags/audiotags.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class AudioMetadata {
  final String title;
  final String? artist;
  final String? album;
  final int? durationSeconds;
  final String? coverImagePath;
  final String? genre;
  final int? year;
  final String? narrator;

  AudioMetadata({
    required this.title,
    this.artist,
    this.album,
    this.durationSeconds,
    this.coverImagePath,
    this.genre,
    this.year,
    this.narrator,
  });
}

@lazySingleton
class AudioMetadataService {
  /// Extract metadata from an audio file
  Future<AudioMetadata?> extractMetadata(File audioFile) async {
    try {
      debugPrint('Extracting metadata from: ${audioFile.path}');

      final tag = await AudioTags.read(audioFile.path);

      if (tag == null) {
        debugPrint('No metadata found in audio file');
        return _createDefaultMetadata(audioFile);
      }

      // Extract cover art if available
      String? coverImagePath;
      if (tag.pictures.isNotEmpty) {
        coverImagePath = await _saveCoverImage(tag.pictures.first.bytes, audioFile.path);
      }

      // Get duration
      int? durationSeconds;
      if (tag.duration != null) {
        durationSeconds = tag.duration!.toInt();
      }

      final title = tag.title?.isNotEmpty == true
          ? tag.title!
          : _extractTitleFromFilename(audioFile.path);

      final artist = tag.trackArtist?.isNotEmpty == true ? tag.trackArtist : null;
      final album = tag.album?.isNotEmpty == true ? tag.album : null;
      final genre = tag.genre?.isNotEmpty == true ? tag.genre : null;
      final year = tag.year;

      debugPrint('Metadata extracted - Title: $title, Artist: $artist, Duration: $durationSeconds');

      return AudioMetadata(
        title: title,
        artist: artist,
        album: album,
        durationSeconds: durationSeconds,
        coverImagePath: coverImagePath,
        genre: genre,
        year: year,
        narrator: artist, // Use artist as narrator for audiobooks
      );
    } catch (e) {
      debugPrint('Error extracting audio metadata: $e');
      return _createDefaultMetadata(audioFile);
    }
  }

  /// Create default metadata from filename
  AudioMetadata _createDefaultMetadata(File audioFile) {
    return AudioMetadata(
      title: _extractTitleFromFilename(audioFile.path),
    );
  }

  /// Extract title from filename
  String _extractTitleFromFilename(String filePath) {
    final filename = path.basenameWithoutExtension(filePath);
    // Remove common patterns like track numbers
    return filename.replaceAll(RegExp(r'^\d+[\s\-_\.]*'), '').trim();
  }

  /// Save cover image to app directory
  Future<String?> _saveCoverImage(List<int> imageBytes, String audioFilePath) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final coversDir = Directory('${directory.path}/audiobook_covers');

      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }

      // Create unique filename based on audio file path
      final filename = path.basenameWithoutExtension(audioFilePath);
      final coverPath = '${coversDir.path}/$filename.jpg';

      final coverFile = File(coverPath);
      await coverFile.writeAsBytes(imageBytes);

      debugPrint('Cover image saved to: $coverPath');
      return coverPath;
    } catch (e) {
      debugPrint('Error saving cover image: $e');
      return null;
    }
  }

  /// Check if file is a supported audio format
  bool isSupportedAudioFormat(String filePath) {
    final extension = path.extension(filePath).toLowerCase();
    const supportedFormats = [
      '.mp3',
      '.m4a',
      '.m4b',
      '.aac',
      '.ogg',
      '.flac',
      '.wav',
      '.opus',
    ];
    return supportedFormats.contains(extension);
  }

  /// Import all audio files from a directory
  Future<List<File>> importAudioFilesFromDirectory(Directory directory) async {
    try {
      debugPrint('Importing audio files from: ${directory.path}');

      final audioFiles = <File>[];
      final entities = await directory.list(recursive: true).toList();

      for (var entity in entities) {
        if (entity is File && isSupportedAudioFormat(entity.path)) {
          audioFiles.add(entity);
        }
      }

      debugPrint('Found ${audioFiles.length} audio files');
      return audioFiles;
    } catch (e) {
      debugPrint('Error importing audio files: $e');
      return [];
    }
  }

  /// Group audio files by album/folder (for multi-file audiobooks)
  Map<String, List<File>> groupAudioFilesByAlbum(List<File> audioFiles) {
    final groups = <String, List<File>>{};

    for (var file in audioFiles) {
      final directory = path.dirname(file.path);
      final folderName = path.basename(directory);

      if (!groups.containsKey(folderName)) {
        groups[folderName] = [];
      }
      groups[folderName]!.add(file);
    }

    // Sort files within each group
    for (var group in groups.values) {
      group.sort((a, b) => a.path.compareTo(b.path));
    }

    return groups;
  }
}

