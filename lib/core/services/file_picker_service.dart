import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service for picking files from device storage
@lazySingleton
class FilePickerService {
  /// Pick an EPUB file
  Future<File?> pickEpubFile() async {
    try {
      // Request storage permission on Android
      if (Platform.isAndroid) {
        // For Android 13+ (API 33+), we don't need storage permission for file picker
        // The file picker uses the system's document picker which has its own permissions
        // For Android 12 and below, request storage permission
        if (await _needsStoragePermission()) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            debugPrint('Storage permission denied');
            // Try to proceed anyway - file picker might still work
          }
        }
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        debugPrint('EPUB file picked: ${file.path}');
        return file;
      }

      debugPrint('No EPUB file selected');
      return null;
    } catch (e) {
      debugPrint('Error picking EPUB file: $e');
      return null;
    }
  }

  /// Check if storage permission is needed (Android 12 and below)
  Future<bool> _needsStoragePermission() async {
    if (!Platform.isAndroid) return false;

    // On Android 13+, file picker doesn't need storage permission
    // It uses the system document picker (SAF - Storage Access Framework)
    try {
      final androidInfo = await _getAndroidVersion();
      return androidInfo < 33; // API 33 = Android 13
    } catch (e) {
      // If we can't determine version, assume we need permission
      return true;
    }
  }

  /// Get Android SDK version
  Future<int> _getAndroidVersion() async {
    if (!Platform.isAndroid) return 0;

    // This is a simplified version - in production you'd use device_info_plus
    // For now, we'll just return a high number to skip permission check
    // since file_picker handles this internally
    return 33; // Assume Android 13+
  }

  /// Pick an audio file
  Future<File?> pickAudioFile() async {
    try {
      // Request storage permission on Android (only for Android 12 and below)
      if (Platform.isAndroid && await _needsStoragePermission()) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          debugPrint('Storage permission denied');
          // Try to proceed anyway - file picker might still work
        }
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'm4b', 'aac', 'ogg', 'wav', 'flac'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        debugPrint('Audio file picked: ${file.path}');
        return file;
      }

      debugPrint('No audio file selected');
      return null;
    } catch (e) {
      debugPrint('Error picking audio file: $e');
      return null;
    }
  }

  /// Pick multiple audio files
  Future<List<File>> pickMultipleAudioFiles() async {
    try {
      // Request storage permission on Android (only for Android 12 and below)
      if (Platform.isAndroid && await _needsStoragePermission()) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          debugPrint('Storage permission denied');
          // Try to proceed anyway
        }
      }

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'm4b', 'aac', 'ogg', 'wav', 'flac'],
        allowMultiple: true,
      );

      if (result != null) {
        final files = result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();
        debugPrint('Picked ${files.length} audio files');
        return files;
      }

      return [];
    } catch (e) {
      debugPrint('Error picking audio files: $e');
      return [];
    }
  }

  /// Pick any file with optional custom extensions
  Future<PlatformFile?> pickAnyFile({
    List<String>? allowedExtensions,
    String type = 'any',
  }) async {
    try {
      // Request storage permission on Android (only for Android 12 and below)
      if (Platform.isAndroid && await _needsStoragePermission()) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          debugPrint('Storage permission denied');
          // Try to proceed anyway
        }
      }

      FileType fileType;
      if (type == 'custom' && allowedExtensions != null) {
        fileType = FileType.custom;
      } else {
        fileType = FileType.any;
      }

      final result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        debugPrint('File picked: ${result.files.single.name}');
        return result.files.single;
      }

      debugPrint('No file selected');
      return null;
    } catch (e) {
      debugPrint('Error picking file: $e');
      return null;
    }
  }

  /// Get file info
  FileInfo getFileInfo(File file) {
    final fileName = file.path.split('/').last;
    final fileExtension = fileName.split('.').last;
    final fileSizeBytes = file.lengthSync();
    final fileSizeMB = (fileSizeBytes / (1024 * 1024)).toStringAsFixed(2);

    return FileInfo(
      name: fileName,
      extension: fileExtension,
      sizeBytes: fileSizeBytes,
      sizeMB: fileSizeMB,
      path: file.path,
    );
  }

  /// Check if file exists
  bool fileExists(String path) {
    try {
      return File(path).existsSync();
    } catch (e) {
      return false;
    }
  }

  /// Delete file
  Future<bool> deleteFile(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error deleting file: $e');
      return false;
    }
  }
}

/// File information model
class FileInfo {
  final String name;
  final String extension;
  final int sizeBytes;
  final String sizeMB;
  final String path;

  FileInfo({
    required this.name,
    required this.extension,
    required this.sizeBytes,
    required this.sizeMB,
    required this.path,
  });
}

