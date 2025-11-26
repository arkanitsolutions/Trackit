import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:injectable/injectable.dart';

/// Service for downloading EPUB files and other media
@singleton
class DownloadService {
  final Dio _dio;
  final Map<String, CancelToken> _activeDownloads = {};
  final Map<String, double> _downloadProgress = {};

  DownloadService(this._dio);

  /// Download an EPUB file from a URL
  /// Returns the local file path on success
  Future<String> downloadEpub({
    required String url,
    required String bookId,
    required String fileName,
    Function(double progress)? onProgress,
  }) async {
    try {
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final epubDir = Directory('${directory.path}/epubs');
      
      // Create directory if it doesn't exist
      if (!await epubDir.exists()) {
        await epubDir.create(recursive: true);
      }

      // Sanitize filename
      final sanitizedFileName = _sanitizeFileName(fileName);
      final filePath = '${epubDir.path}/$sanitizedFileName';

      // Check if file already exists
      final file = File(filePath);
      if (await file.exists()) {
        return filePath;
      }

      // Create cancel token for this download
      final cancelToken = CancelToken();
      _activeDownloads[bookId] = cancelToken;

      // Download the file
      await _dio.download(
        url,
        filePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            _downloadProgress[bookId] = progress;
            onProgress?.call(progress);
          }
        },
      );

      // Clean up
      _activeDownloads.remove(bookId);
      _downloadProgress.remove(bookId);

      return filePath;
    } catch (e) {
      // Clean up on error
      _activeDownloads.remove(bookId);
      _downloadProgress.remove(bookId);
      rethrow;
    }
  }

  /// Download an audio file from a URL
  /// Returns the local file path on success
  Future<String> downloadAudio({
    required String url,
    required String audiobookId,
    required String fileName,
    Function(double progress)? onProgress,
  }) async {
    try {
      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${directory.path}/audiobooks');
      
      // Create directory if it doesn't exist
      if (!await audioDir.exists()) {
        await audioDir.create(recursive: true);
      }

      // Sanitize filename
      final sanitizedFileName = _sanitizeFileName(fileName);
      final filePath = '${audioDir.path}/$sanitizedFileName';

      // Check if file already exists
      final file = File(filePath);
      if (await file.exists()) {
        return filePath;
      }

      // Create cancel token for this download
      final cancelToken = CancelToken();
      _activeDownloads[audiobookId] = cancelToken;

      // Download the file
      await _dio.download(
        url,
        filePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            _downloadProgress[audiobookId] = progress;
            onProgress?.call(progress);
          }
        },
      );

      // Clean up
      _activeDownloads.remove(audiobookId);
      _downloadProgress.remove(audiobookId);

      return filePath;
    } catch (e) {
      // Clean up on error
      _activeDownloads.remove(audiobookId);
      _downloadProgress.remove(audiobookId);
      rethrow;
    }
  }

  /// Cancel an active download
  void cancelDownload(String itemId) {
    final cancelToken = _activeDownloads[itemId];
    if (cancelToken != null && !cancelToken.isCancelled) {
      cancelToken.cancel('Download cancelled by user');
      _activeDownloads.remove(itemId);
      _downloadProgress.remove(itemId);
    }
  }

  /// Get download progress for an item (0.0 to 1.0)
  double? getDownloadProgress(String itemId) {
    return _downloadProgress[itemId];
  }

  /// Check if an item is currently being downloaded
  bool isDownloading(String itemId) {
    return _activeDownloads.containsKey(itemId);
  }

  /// Delete a downloaded EPUB file
  Future<bool> deleteEpub(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Delete a downloaded audio file
  Future<bool> deleteAudio(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Get the size of a downloaded file in bytes
  Future<int?> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Check if a file exists at the given path
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Get all downloaded EPUB files
  Future<List<String>> getDownloadedEpubs() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final epubDir = Directory('${directory.path}/epubs');
      
      if (!await epubDir.exists()) {
        return [];
      }

      final files = await epubDir.list().toList();
      return files
          .whereType<File>()
          .where((file) => file.path.endsWith('.epub'))
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get all downloaded audio files
  Future<List<String>> getDownloadedAudioFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final audioDir = Directory('${directory.path}/audiobooks');
      
      if (!await audioDir.exists()) {
        return [];
      }

      final files = await audioDir.list().toList();
      return files
          .whereType<File>()
          .where((file) => 
              file.path.endsWith('.mp3') || 
              file.path.endsWith('.m4a') ||
              file.path.endsWith('.m4b'))
          .map((file) => file.path)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Sanitize a filename to remove invalid characters
  String _sanitizeFileName(String fileName) {
    // Remove or replace invalid characters
    String sanitized = fileName.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    
    // Ensure it has .epub extension if it's an EPUB file
    if (!sanitized.toLowerCase().endsWith('.epub') && 
        !sanitized.toLowerCase().endsWith('.mp3') &&
        !sanitized.toLowerCase().endsWith('.m4a') &&
        !sanitized.toLowerCase().endsWith('.m4b')) {
      sanitized = '$sanitized.epub';
    }
    
    return sanitized;
  }

  /// Clear all download progress tracking
  void clearProgress() {
    _downloadProgress.clear();
  }

  /// Cancel all active downloads
  void cancelAllDownloads() {
    for (final cancelToken in _activeDownloads.values) {
      if (!cancelToken.isCancelled) {
        cancelToken.cancel('All downloads cancelled');
      }
    }
    _activeDownloads.clear();
    _downloadProgress.clear();
  }
}

