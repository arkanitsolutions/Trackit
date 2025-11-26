import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../../core/services/epub_metadata_service.dart';
import '../../../../core/di/injection.dart';
import '../bloc/add_media_bloc.dart';
import '../bloc/add_media_event.dart';
import '../bloc/add_media_state.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';

class CreateCustomMediaPage extends StatefulWidget {
  final String mediaType; // 'book', 'movie', 'audiobook', 'tv_series', 'video_game'

  const CreateCustomMediaPage({
    super.key,
    required this.mediaType,
  });

  @override
  State<CreateCustomMediaPage> createState() => _CreateCustomMediaPageState();
}

class _CreateCustomMediaPageState extends State<CreateCustomMediaPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();
  
  // Common fields
  String? _coverImagePath;
  
  // Book/Audiobook fields
  final _authorController = TextEditingController();
  final _isbnController = TextEditingController();
  final _pageCountController = TextEditingController();
  final _publisherController = TextEditingController();

  // Book progress fields
  final _currentPageController = TextEditingController();
  final _progressPercentageController = TextEditingController();
  bool _usePageProgress = true; // Toggle between page and percentage input
  String? _epubFilePath;

  // Movie fields
  final _directorController = TextEditingController();
  final _runtimeController = TextEditingController();
  final _releaseYearController = TextEditingController();

  // Audiobook fields
  final _narratorController = TextEditingController();
  final _durationHoursController = TextEditingController();
  final _durationMinutesController = TextEditingController();

  // TV Series fields
  final _creatorController = TextEditingController();
  final _totalSeasonsController = TextEditingController();
  final _totalEpisodesController = TextEditingController();
  final _currentSeasonController = TextEditingController();
  final _currentEpisodeController = TextEditingController();

  // Video Game fields
  final _developerController = TextEditingController();
  final _platformController = TextEditingController();
  final _hoursPlayedController = TextEditingController();
  final _completionPercentageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _pageCountController.dispose();
    _publisherController.dispose();
    _currentPageController.dispose();
    _progressPercentageController.dispose();
    _directorController.dispose();
    _runtimeController.dispose();
    _releaseYearController.dispose();
    _narratorController.dispose();
    _durationHoursController.dispose();
    _durationMinutesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _coverImagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text('Choose Image Source', style: TextStyle(color: AppTheme.pureWhite)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.accentBlue),
              title: const Text('Gallery', style: TextStyle(color: AppTheme.pureWhite)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppTheme.accentBlue),
              title: const Text('Camera', style: TextStyle(color: AppTheme.pureWhite)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickEpubFile() async {
    try {
      final filePickerService = getIt<FilePickerService>();
      final file = await filePickerService.pickEpubFile();

      if (file != null) {
        setState(() {
          _epubFilePath = file.path;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Extracting metadata from EPUB...'),
              backgroundColor: AppTheme.accentBlue,
              duration: Duration(seconds: 2),
            ),
          );
        }

        // Extract metadata from EPUB
        await _extractEpubMetadata(file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick EPUB file: $e')),
        );
      }
    }
  }

  Future<void> _extractEpubMetadata(File epubFile) async {
    try {
      final epubMetadataService = getIt<EpubMetadataService>();
      final metadata = await epubMetadataService.extractMetadata(epubFile);

      if (metadata != null && mounted) {
        setState(() {
          // Auto-fill form fields with extracted metadata
          if (_titleController.text.isEmpty) {
            _titleController.text = metadata.title;
          }
          if (_authorController.text.isEmpty && metadata.author.isNotEmpty) {
            _authorController.text = metadata.author;
          }
          if (_descriptionController.text.isEmpty && metadata.description != null) {
            _descriptionController.text = metadata.description!;
          }
          if (_publisherController.text.isEmpty && metadata.publisher != null) {
            _publisherController.text = metadata.publisher!;
          }
          if (_isbnController.text.isEmpty && metadata.isbn != null) {
            _isbnController.text = metadata.isbn!;
          }
          if (metadata.coverImagePath != null) {
            _coverImagePath = metadata.coverImagePath;
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Metadata extracted successfully!'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to extract metadata: $e')),
        );
      }
    }
  }

  void _updateProgressFromPage() {
    final currentPage = int.tryParse(_currentPageController.text);
    final totalPages = int.tryParse(_pageCountController.text);

    if (currentPage != null && totalPages != null && totalPages > 0) {
      final percentage = (currentPage / totalPages * 100).clamp(0, 100);
      _progressPercentageController.text = percentage.toStringAsFixed(1);
    }
  }

  void _updateProgressFromPercentage() {
    final percentage = double.tryParse(_progressPercentageController.text);
    final totalPages = int.tryParse(_pageCountController.text);

    if (percentage != null && totalPages != null && totalPages > 0) {
      final currentPage = (totalPages * percentage / 100).round().clamp(0, totalPages);
      _currentPageController.text = currentPage.toString();
    }
  }

  void _createMedia() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final customFields = <String, dynamic>{};

    switch (widget.mediaType) {
      case 'book':
        if (_authorController.text.isNotEmpty) {
          customFields['author'] = _authorController.text;
        }
        if (_isbnController.text.isNotEmpty) {
          customFields['isbn'] = _isbnController.text;
        }
        if (_pageCountController.text.isNotEmpty) {
          customFields['pageCount'] = int.tryParse(_pageCountController.text);
        }
        if (_publisherController.text.isNotEmpty) {
          customFields['publisher'] = _publisherController.text;
        }
        if (_epubFilePath != null) {
          customFields['filePath'] = _epubFilePath;
        }

        // Add reading progress
        final progressPercentage = double.tryParse(_progressPercentageController.text);
        if (progressPercentage != null && progressPercentage > 0) {
          customFields['initialProgressPercentage'] = progressPercentage / 100; // Convert to 0-1 range

          // Store position as page number if available
          final currentPage = int.tryParse(_currentPageController.text);
          if (currentPage != null && currentPage > 0) {
            customFields['initialProgressPosition'] = 'page $currentPage';
          }
        }
        break;

      case 'movie':
        if (_directorController.text.isNotEmpty) {
          customFields['director'] = _directorController.text;
        }
        if (_runtimeController.text.isNotEmpty) {
          customFields['runtime'] = int.tryParse(_runtimeController.text);
        }
        if (_releaseYearController.text.isNotEmpty) {
          customFields['releaseYear'] = int.tryParse(_releaseYearController.text);
        }
        break;

      case 'audiobook':
        if (_authorController.text.isNotEmpty) {
          customFields['author'] = _authorController.text;
        }
        if (_narratorController.text.isNotEmpty) {
          customFields['narrator'] = _narratorController.text;
        }
        if (_durationHoursController.text.isNotEmpty || _durationMinutesController.text.isNotEmpty) {
          final hours = int.tryParse(_durationHoursController.text) ?? 0;
          final minutes = int.tryParse(_durationMinutesController.text) ?? 0;
          customFields['durationSeconds'] = (hours * 3600) + (minutes * 60);
        }
        if (_publisherController.text.isNotEmpty) {
          customFields['publisher'] = _publisherController.text;
        }
        break;

      case 'tv_series':
        if (_creatorController.text.isNotEmpty) {
          customFields['creator'] = _creatorController.text;
        }
        if (_totalSeasonsController.text.isNotEmpty) {
          customFields['totalSeasons'] = int.tryParse(_totalSeasonsController.text);
        }
        if (_totalEpisodesController.text.isNotEmpty) {
          customFields['totalEpisodes'] = int.tryParse(_totalEpisodesController.text);
        }
        if (_currentSeasonController.text.isNotEmpty) {
          customFields['currentSeason'] = int.tryParse(_currentSeasonController.text);
        }
        if (_currentEpisodeController.text.isNotEmpty) {
          customFields['currentEpisode'] = int.tryParse(_currentEpisodeController.text);
        }
        break;

      case 'video_game':
        if (_developerController.text.isNotEmpty) {
          customFields['developer'] = _developerController.text;
        }
        if (_platformController.text.isNotEmpty) {
          customFields['platform'] = _platformController.text;
        }
        if (_hoursPlayedController.text.isNotEmpty) {
          customFields['hoursPlayed'] = int.tryParse(_hoursPlayedController.text);
        }
        if (_completionPercentageController.text.isNotEmpty) {
          customFields['completionPercentage'] = double.tryParse(_completionPercentageController.text);
        }
        break;
    }

    context.read<AddMediaBloc>().add(
          CreateCustomMediaEvent(
            type: widget.mediaType,
            title: _titleController.text,
            coverImagePath: _coverImagePath,
            description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
            customFields: customFields,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddMediaBloc, AddMediaState>(
      listener: (context, state) {
        if (state is AddMediaSearchResults && state.results.isNotEmpty) {
          // Add the created media to library
          context.read<LibraryBloc>().add(AddMediaItemEvent(state.results.first));

          // Show success message and go back
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_getMediaTypeName()} created successfully!'),
              backgroundColor: AppTheme.successColor,
            ),
          );
          Navigator.pop(context);
        } else if (state is AddMediaError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.deepCharcoal,
        appBar: AppBar(
          backgroundColor: AppTheme.richBlack,
          foregroundColor: AppTheme.pureWhite,
          title: Text('Create ${_getMediaTypeName()}'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildCoverImageSection(),
                const SizedBox(height: 24),
                _buildTitleField(),
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 24),
                ..._buildTypeSpecificFields(),
                const SizedBox(height: 32),
                _buildCreateButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getMediaTypeName() {
    switch (widget.mediaType) {
      case 'book':
        return 'Book';
      case 'movie':
        return 'Movie';
      case 'audiobook':
        return 'Audiobook';
      case 'tv_series':
        return 'TV Series';
      case 'video_game':
        return 'Video Game';
      default:
        return 'Media';
    }
  }

  Widget _buildCoverImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cover Image',
          style: TextStyle(
            color: AppTheme.lightGray,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: _showImageSourceDialog,
            child: Container(
              width: 160,
              height: 240,
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                border: Border.all(
                  color: AppTheme.slateGray.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: _coverImagePath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                      child: Image.file(
                        File(_coverImagePath!),
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 48,
                          color: AppTheme.accentBlue,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add Cover',
                          style: TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Title *',
        labelStyle: const TextStyle(color: AppTheme.lightGray),
        filled: true,
        fillColor: AppTheme.charcoal,
        border: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.accentBlue, width: 2),
        ),
      ),
      style: const TextStyle(color: AppTheme.pureWhite),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a title';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Description',
        labelStyle: const TextStyle(color: AppTheme.lightGray),
        filled: true,
        fillColor: AppTheme.charcoal,
        border: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.accentBlue, width: 2),
        ),
      ),
      style: const TextStyle(color: AppTheme.pureWhite),
      maxLines: 4,
    );
  }

  List<Widget> _buildTypeSpecificFields() {
    switch (widget.mediaType) {
      case 'book':
        return _buildBookFields();
      case 'movie':
        return _buildMovieFields();
      case 'audiobook':
        return _buildAudiobookFields();
      case 'tv_series':
        return _buildTvSeriesFields();
      case 'video_game':
        return _buildVideoGameFields();
      default:
        return [];
    }
  }

  List<Widget> _buildBookFields() {
    return [
      const Text(
        'Book Details',
        style: TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      _buildTextField(_authorController, 'Author'),
      const SizedBox(height: 16),
      _buildTextField(_isbnController, 'ISBN'),
      const SizedBox(height: 16),
      _buildTextField(
        _pageCountController,
        'Page Count',
        keyboardType: TextInputType.number,
        onChanged: (_) {
          if (_usePageProgress) {
            _updateProgressFromPage();
          } else {
            _updateProgressFromPercentage();
          }
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(_publisherController, 'Publisher'),
      const SizedBox(height: 24),

      // EPUB File Upload Section
      _buildEpubFileSection(),
      const SizedBox(height: 24),

      // Reading Progress Section
      _buildReadingProgressSection(),
    ];
  }

  List<Widget> _buildMovieFields() {
    return [
      const Text(
        'Movie Details',
        style: TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      _buildTextField(_directorController, 'Director'),
      const SizedBox(height: 16),
      _buildTextField(_runtimeController, 'Runtime (minutes)', keyboardType: TextInputType.number),
      const SizedBox(height: 16),
      _buildTextField(_releaseYearController, 'Release Year', keyboardType: TextInputType.number),
    ];
  }

  List<Widget> _buildAudiobookFields() {
    return [
      const Text(
        'Audiobook Details',
        style: TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      _buildTextField(_authorController, 'Author'),
      const SizedBox(height: 16),
      _buildTextField(_narratorController, 'Narrator'),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _buildTextField(_durationHoursController, 'Hours', keyboardType: TextInputType.number),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTextField(_durationMinutesController, 'Minutes', keyboardType: TextInputType.number),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _buildTextField(_publisherController, 'Publisher'),
    ];
  }

  List<Widget> _buildTvSeriesFields() {
    return [
      const Text(
        'TV Series Details',
        style: TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      _buildTextField(_creatorController, 'Creator/Director'),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _buildTextField(_totalSeasonsController, 'Total Seasons', keyboardType: TextInputType.number),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTextField(_totalEpisodesController, 'Total Episodes', keyboardType: TextInputType.number),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _buildTextField(_currentSeasonController, 'Current Season', keyboardType: TextInputType.number),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTextField(_currentEpisodeController, 'Current Episode', keyboardType: TextInputType.number),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildVideoGameFields() {
    return [
      const Text(
        'Video Game Details',
        style: TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      _buildTextField(_developerController, 'Developer/Studio'),
      const SizedBox(height: 16),
      _buildTextField(_platformController, 'Platform (e.g., PlayStation, Xbox, PC)'),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _buildTextField(_hoursPlayedController, 'Hours Played', keyboardType: TextInputType.number),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTextField(_completionPercentageController, 'Completion %', keyboardType: TextInputType.number),
          ),
        ],
      ),
    ];
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppTheme.lightGray),
        filled: true,
        fillColor: AppTheme.charcoal,
        border: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppTheme.mediumRadius,
          borderSide: BorderSide(color: AppTheme.accentBlue, width: 2),
        ),
      ),
      style: const TextStyle(color: AppTheme.pureWhite),
      keyboardType: keyboardType,
      onChanged: onChanged,
    );
  }

  Widget _buildEpubFileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'EPUB File (Optional)',
          style: TextStyle(
            color: AppTheme.lightGray,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.charcoal,
            borderRadius: AppTheme.mediumRadius,
            border: Border.all(
              color: _epubFilePath != null ? AppTheme.accentBlue : AppTheme.slateGray.withOpacity(0.3),
              width: _epubFilePath != null ? 2 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _pickEpubFile,
              borderRadius: AppTheme.mediumRadius,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _epubFilePath != null ? Icons.check_circle : Icons.upload_file,
                      color: _epubFilePath != null ? AppTheme.accentBlue : AppTheme.lightGray,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _epubFilePath != null ? 'EPUB File Selected' : 'Upload EPUB File',
                            style: TextStyle(
                              color: _epubFilePath != null ? AppTheme.accentBlue : AppTheme.pureWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _epubFilePath != null
                                ? _epubFilePath!.split('/').last
                                : 'Tap to select an EPUB file from your device',
                            style: const TextStyle(
                              color: AppTheme.lightGray,
                              fontSize: 12,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (_epubFilePath != null)
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.lightGray),
                        onPressed: () {
                          setState(() {
                            _epubFilePath = null;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_epubFilePath != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'You can read this EPUB file directly in the app after creating the book',
              style: TextStyle(
                color: AppTheme.accentBlue.withOpacity(0.8),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReadingProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Reading Progress (Optional)',
              style: TextStyle(
                color: AppTheme.lightGray,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.richBlack,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildProgressToggleButton('Pages', _usePageProgress),
                  _buildProgressToggleButton('Percent', !_usePageProgress),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_usePageProgress)
          _buildTextField(
            _currentPageController,
            'Current Page',
            keyboardType: TextInputType.number,
            onChanged: (_) => _updateProgressFromPage(),
          )
        else
          _buildTextField(
            _progressPercentageController,
            'Progress Percentage (0-100)',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _updateProgressFromPercentage(),
          ),
        if (_progressPercentageController.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _usePageProgress
                  ? 'Progress: ${_progressPercentageController.text}%'
                  : 'Current Page: ${_currentPageController.text}',
              style: TextStyle(
                color: AppTheme.accentBlue.withOpacity(0.8),
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProgressToggleButton(String label, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _usePageProgress = label == 'Pages';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.pureWhite : AppTheme.lightGray,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    return BlocBuilder<AddMediaBloc, AddMediaState>(
      builder: (context, state) {
        final isLoading = state is AddMediaSearching;

        return ElevatedButton(
          onPressed: isLoading ? null : _createMedia,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentBlue,
            foregroundColor: AppTheme.pureWhite,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: const RoundedRectangleBorder(
              borderRadius: AppTheme.mediumRadius,
            ),
            elevation: 0,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.pureWhite),
                  ),
                )
              : Text(
                  'Create ${_getMediaTypeName()}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        );
      },
    );
  }
}

