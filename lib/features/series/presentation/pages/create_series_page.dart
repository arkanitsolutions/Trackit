import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/series.dart';
import '../bloc/series_bloc.dart';
import '../bloc/series_event.dart';
import '../bloc/series_state.dart';

class CreateSeriesPage extends StatelessWidget {
  final Series? existingSeries;

  const CreateSeriesPage({super.key, this.existingSeries});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SeriesBloc>(),
      child: BlocListener<SeriesBloc, SeriesState>(
        listener: (context, state) {
          if (state is SeriesOperationSuccess) {
            // Show success message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.successColor,
                duration: const Duration(seconds: 2),
              ),
            );
            // Navigate back
            context.pop();
          } else if (state is SeriesError) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
        child: _CreateSeriesPageContent(existingSeries: existingSeries),
      ),
    );
  }
}

class _CreateSeriesPageContent extends StatefulWidget {
  final Series? existingSeries;

  const _CreateSeriesPageContent({this.existingSeries});

  @override
  State<_CreateSeriesPageContent> createState() => _CreateSeriesPageContentState();
}

class _CreateSeriesPageContentState extends State<_CreateSeriesPageContent> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _authorController;
  late TextEditingController _creatorController;
  late TextEditingController _descriptionController;
  late TextEditingController _totalItemsController;
  late TextEditingController _totalSeasonsController;
  late TextEditingController _totalEpisodesController;
  late TextEditingController _platformController;
  late TextEditingController _franchiseController;

  String _selectedMediaType = 'book';
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _selectedMediaType = widget.existingSeries?.mediaType ?? 'book';
    _nameController = TextEditingController(text: widget.existingSeries?.name ?? '');
    _authorController = TextEditingController(text: widget.existingSeries?.author ?? '');
    _creatorController = TextEditingController(text: widget.existingSeries?.creator ?? '');
    _descriptionController = TextEditingController(text: widget.existingSeries?.description ?? '');
    _totalItemsController = TextEditingController(
      text: widget.existingSeries?.totalItems.toString() ?? '',
    );
    _totalSeasonsController = TextEditingController(
      text: widget.existingSeries?.totalSeasons?.toString() ?? '',
    );
    _totalEpisodesController = TextEditingController(
      text: widget.existingSeries?.totalEpisodes?.toString() ?? '',
    );
    _platformController = TextEditingController(text: widget.existingSeries?.platform ?? '');
    _franchiseController = TextEditingController(text: widget.existingSeries?.franchise ?? '');
    _isCompleted = widget.existingSeries?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _authorController.dispose();
    _creatorController.dispose();
    _descriptionController.dispose();
    _totalItemsController.dispose();
    _totalSeasonsController.dispose();
    _totalEpisodesController.dispose();
    _platformController.dispose();
    _franchiseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingSeries != null;

    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      appBar: AppBar(
        backgroundColor: AppTheme.charcoal,
        title: Text(
          isEditing ? 'Edit Series' : 'Create Series',
          style: const TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppTheme.pureWhite),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Media Type Selector
              const Text(
                'Media Type *',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.charcoal,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedMediaType,
                    isExpanded: true,
                    dropdownColor: AppTheme.charcoal,
                    style: const TextStyle(color: AppTheme.pureWhite, fontSize: 16),
                    items: const [
                      DropdownMenuItem(value: 'book', child: Text('📚 Book Series')),
                      DropdownMenuItem(value: 'tv_series', child: Text('📺 TV Series')),
                      DropdownMenuItem(value: 'movie', child: Text('🎬 Movie Franchise')),
                      DropdownMenuItem(value: 'video_game', child: Text('🎮 Video Game Series')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedMediaType = value!;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Series Name
              const Text(
                'Series Name *',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AppTheme.pureWhite),
                decoration: InputDecoration(
                  hintText: _getNameHint(),
                  hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                  filled: true,
                  fillColor: AppTheme.charcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a series name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Author/Creator (conditional)
              if (_selectedMediaType == 'book') ...[
                const Text(
                  'Author',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _authorController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: InputDecoration(
                    hintText: 'e.g., J.K. Rowling',
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                const Text(
                  'Creator/Studio',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _creatorController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: InputDecoration(
                    hintText: _getCreatorHint(),
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Total Items
              Text(
                _getTotalItemsLabel(),
                style: const TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _totalItemsController,
                style: const TextStyle(color: AppTheme.pureWhite),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: _getTotalItemsHint(),
                  hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                  filled: true,
                  fillColor: AppTheme.charcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // TV Series specific fields
              if (_selectedMediaType == 'tv_series') ...[
                const Text(
                  'Total Seasons',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _totalSeasonsController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g., 8',
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Total Episodes',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _totalEpisodesController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'e.g., 73',
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Video Game specific fields
              if (_selectedMediaType == 'video_game') ...[
                const Text(
                  'Platform',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _platformController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: InputDecoration(
                    hintText: 'e.g., PlayStation, Xbox, PC',
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Movie franchise specific fields
              if (_selectedMediaType == 'movie') ...[
                const Text(
                  'Franchise',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _franchiseController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: InputDecoration(
                    hintText: 'e.g., Marvel Cinematic Universe',
                    hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                    filled: true,
                    fillColor: AppTheme.charcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Description
              const Text(
                'Description',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: AppTheme.pureWhite),
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Brief description of the series...',
                  hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                  filled: true,
                  fillColor: AppTheme.charcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Completed toggle
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.charcoal,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Series Completed',
                      style: TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 16,
                      ),
                    ),
                    Switch(
                      value: _isCompleted,
                      onChanged: (value) {
                        setState(() {
                          _isCompleted = value;
                        });
                      },
                      activeColor: AppTheme.accentBlue,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveSeries,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isEditing ? 'Update Series' : 'Create Series',
                    style: const TextStyle(
                      color: AppTheme.deepCharcoal,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveSeries() {
    if (_formKey.currentState!.validate()) {
      final series = Series(
        id: widget.existingSeries?.id ?? const Uuid().v4(),
        name: _nameController.text,
        mediaType: _selectedMediaType,
        author: _authorController.text.isEmpty ? null : _authorController.text,
        creator: _creatorController.text.isEmpty ? null : _creatorController.text,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        totalItems: int.tryParse(_totalItemsController.text) ?? 0,
        mediaItemIds: widget.existingSeries?.mediaItemIds ?? [],
        createdAt: widget.existingSeries?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        isCompleted: _isCompleted,
        totalSeasons: _totalSeasonsController.text.isEmpty
            ? null
            : int.tryParse(_totalSeasonsController.text),
        totalEpisodes: _totalEpisodesController.text.isEmpty
            ? null
            : int.tryParse(_totalEpisodesController.text),
        platform: _platformController.text.isEmpty ? null : _platformController.text,
        franchise: _franchiseController.text.isEmpty ? null : _franchiseController.text,
      );

      if (widget.existingSeries != null) {
        context.read<SeriesBloc>().add(UpdateSeries(series));
      } else {
        context.read<SeriesBloc>().add(CreateSeries(series));
      }

      // Don't pop immediately - let the BlocListener handle navigation after success
    }
  }

  String _getNameHint() {
    switch (_selectedMediaType) {
      case 'book':
        return 'e.g., Harry Potter';
      case 'tv_series':
        return 'e.g., Breaking Bad';
      case 'movie':
        return 'e.g., The Lord of the Rings';
      case 'video_game':
        return 'e.g., The Witcher';
      default:
        return 'Enter series name';
    }
  }

  String _getCreatorHint() {
    switch (_selectedMediaType) {
      case 'tv_series':
        return 'e.g., Vince Gilligan';
      case 'movie':
        return 'e.g., Peter Jackson';
      case 'video_game':
        return 'e.g., CD Projekt Red';
      default:
        return 'Enter creator/studio';
    }
  }

  String _getTotalItemsLabel() {
    switch (_selectedMediaType) {
      case 'book':
        return 'Total Books in Series';
      case 'tv_series':
        return 'Total Seasons';
      case 'movie':
        return 'Total Movies';
      case 'video_game':
        return 'Total Games';
      default:
        return 'Total Items';
    }
  }

  String _getTotalItemsHint() {
    switch (_selectedMediaType) {
      case 'book':
        return 'e.g., 7';
      case 'tv_series':
        return 'e.g., 5';
      case 'movie':
        return 'e.g., 3';
      case 'video_game':
        return 'e.g., 4';
      default:
        return 'Enter total';
    }
  }
}

