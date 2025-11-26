import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/audio_metadata_service.dart';
import '../../../../core/utils/constants.dart';
import '../../domain/entities/audiobook.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';

class AudiobookUploadPage extends StatefulWidget {
  const AudiobookUploadPage({super.key});

  @override
  State<AudiobookUploadPage> createState() => _AudiobookUploadPageState();
}

class _AudiobookUploadPageState extends State<AudiobookUploadPage> {
  final _audioMetadataService = getIt<AudioMetadataService>();
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _narratorController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedFilePath;
  String? _coverImagePath;
  int? _durationSeconds;
  bool _isProcessing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _narratorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'm4a', 'm4b', 'aac', 'ogg', 'flac', 'wav', 'opus'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() => _isProcessing = true);

        final filePath = result.files.single.path!;
        _selectedFilePath = filePath;

        // Extract metadata
        final metadata = await _audioMetadataService.extractMetadata(File(filePath));

        if (metadata != null) {
          setState(() {
            _titleController.text = metadata.title;
            _authorController.text = metadata.artist ?? '';
            _narratorController.text = metadata.narrator ?? metadata.artist ?? '';
            _coverImagePath = metadata.coverImagePath;
            _durationSeconds = metadata.durationSeconds;
          });
        }

        setState(() => _isProcessing = false);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    }
  }

  Future<void> _pickFolder() async {
    try {
      final result = await FilePicker.platform.getDirectoryPath();

      if (result != null) {
        setState(() => _isProcessing = true);

        final directory = Directory(result);
        final audioFiles = await _audioMetadataService.importAudioFilesFromDirectory(directory);

        if (audioFiles.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No audio files found in the selected folder')),
            );
          }
          setState(() => _isProcessing = false);
          return;
        }

        // Group files by folder (for multi-file audiobooks)
        final groups = _audioMetadataService.groupAudioFilesByAlbum(audioFiles);

        // Show dialog to import all or select specific groups
        if (mounted) {
          await _showImportDialog(groups);
        }

        setState(() => _isProcessing = false);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error importing folder: $e')),
        );
      }
    }
  }

  Future<void> _showImportDialog(Map<String, List<File>> groups) async {
    final selectedGroups = <String>{};

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Import Audiobooks'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: groups.entries.map((entry) {
                final folderName = entry.key;
                final files = entry.value;
                final isSelected = selectedGroups.contains(folderName);

                return CheckboxListTile(
                  title: Text(folderName),
                  subtitle: Text('${files.length} file(s)'),
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedGroups.add(folderName);
                      } else {
                        selectedGroups.remove(folderName);
                      }
                    });
                  },
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedGroups.isEmpty
                  ? null
                  : () async {
                      Navigator.of(context).pop();
                      await _importSelectedGroups(groups, selectedGroups);
                    },
              child: const Text('Import Selected'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importSelectedGroups(
    Map<String, List<File>> groups,
    Set<String> selectedGroups,
  ) async {
    setState(() => _isProcessing = true);

    int imported = 0;

    for (var groupName in selectedGroups) {
      final files = groups[groupName]!;

      // For multi-file audiobooks, use the first file for metadata
      final firstFile = files.first;
      final metadata = await _audioMetadataService.extractMetadata(firstFile);

      if (metadata != null) {
        // Calculate total duration for multi-file audiobooks
        int? totalDuration = metadata.durationSeconds;
        if (files.length > 1) {
          totalDuration = 0;
          for (var file in files) {
            final fileMeta = await _audioMetadataService.extractMetadata(file);
            if (fileMeta?.durationSeconds != null) {
              totalDuration = totalDuration! + fileMeta!.durationSeconds!;
            }
          }
        }

        final audiobook = AudioBook(
          id: const Uuid().v4(),
          title: metadata.title,
          author: metadata.artist,
          narrator: metadata.narrator,
          coverUrl: metadata.coverImagePath,
          filePath: files.length == 1 ? firstFile.path : null, // Single file only
          filePaths: files.length > 1 ? files.map((f) => f.path).toList() : [], // Multi-file
          durationSeconds: totalDuration,
          addedDate: DateTime.now(),
          status: MediaStatus.todo,
        );

        if (mounted) {
          context.read<LibraryBloc>().add(AddMediaItemEvent(audiobook));
          imported++;
        }
      }
    }

    setState(() => _isProcessing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported $imported audiobook(s)')),
      );
      Navigator.of(context).pop();
    }
  }

  void _saveAudiobook() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFilePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an audio file')),
      );
      return;
    }

    final audiobook = AudioBook(
      id: const Uuid().v4(),
      title: _titleController.text.trim(),
      author: _authorController.text.trim().isEmpty ? null : _authorController.text.trim(),
      narrator: _narratorController.text.trim().isEmpty ? null : _narratorController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      coverUrl: _coverImagePath,
      filePath: _selectedFilePath,
      durationSeconds: _durationSeconds,
      addedDate: DateTime.now(),
      status: MediaStatus.todo,
    );

    context.read<LibraryBloc>().add(AddMediaItemEvent(audiobook));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Audiobook added successfully!')),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Audiobook'),
        actions: [
          if (!_isProcessing)
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveAudiobook,
            ),
        ],
      ),
      body: _isProcessing
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing audio file...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Import buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _pickAudioFile,
                            icon: const Icon(Icons.audiotrack),
                            label: const Text('Pick Audio File'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _pickFolder,
                            icon: const Icon(Icons.folder),
                            label: const Text('Import Folder'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Cover image preview
                    if (_coverImagePath != null)
                      Center(
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(File(_coverImagePath!)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // Form fields
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _authorController,
                      decoration: const InputDecoration(
                        labelText: 'Author',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _narratorController,
                      decoration: const InputDecoration(
                        labelText: 'Narrator',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

