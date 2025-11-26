import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';

class AdvancedSearchSheet extends StatefulWidget {
  const AdvancedSearchSheet({super.key});

  @override
  State<AdvancedSearchSheet> createState() => _AdvancedSearchSheetState();
}

class _AdvancedSearchSheetState extends State<AdvancedSearchSheet> {
  final _searchController = TextEditingController();
  String? _selectedType;
  String? _selectedStatus;
  String? _selectedGenre;
  int? _minYear;
  int? _maxYear;
  double? _minRating;
  String? _sortBy;
  bool _sortAscending = true;

  final List<String> _genres = [
    'Fiction',
    'Non-Fiction',
    'Science Fiction',
    'Fantasy',
    'Mystery',
    'Thriller',
    'Romance',
    'Horror',
    'Biography',
    'History',
    'Self-Help',
    'Business',
    'Action',
    'Comedy',
    'Drama',
    'Documentary',
  ];

  final List<String> _sortOptions = [
    'title',
    'dateAdded',
    'rating',
    'year',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchField(),
                  const SizedBox(height: 24),
                  _buildTypeFilter(),
                  const SizedBox(height: 24),
                  _buildStatusFilter(),
                  const SizedBox(height: 24),
                  _buildGenreFilter(),
                  const SizedBox(height: 24),
                  _buildYearFilter(),
                  const SizedBox(height: 24),
                  _buildRatingFilter(),
                  const SizedBox(height: 24),
                  _buildSortOptions(),
                  const SizedBox(height: 32),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppTheme.gray12,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_list_rounded, color: AppTheme.accentBlue),
          const SizedBox(width: 12),
          Text(
            'Advanced Search & Filters',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
            color: AppTheme.textSecondaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Query',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Search by title, author, or description...',
            prefixIcon: Icon(Icons.search_rounded),
            filled: true,
            fillColor: AppTheme.gray11,
            border: OutlineInputBorder(
              borderRadius: AppTheme.mediumRadius,
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Media Type',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip('All Types', _selectedType == null, () {
              setState(() => _selectedType = null);
            }),
            _buildFilterChip('Books', _selectedType == 'book', () {
              setState(() => _selectedType = 'book');
            }),
            _buildFilterChip('Movies', _selectedType == 'movie', () {
              setState(() => _selectedType = 'movie');
            }),
            _buildFilterChip('Audiobooks', _selectedType == 'audiobook', () {
              setState(() => _selectedType = 'audiobook');
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip('All Status', _selectedStatus == null, () {
              setState(() => _selectedStatus = null);
            }),
            _buildFilterChip('To Do', _selectedStatus == 'todo', () {
              setState(() => _selectedStatus = 'todo');
            }),
            _buildFilterChip('In Progress', _selectedStatus == 'in_progress', () {
              setState(() => _selectedStatus = 'in_progress');
            }),
            _buildFilterChip('Done', _selectedStatus == 'done', () {
              setState(() => _selectedStatus = 'done');
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildGenreFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Genre',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedGenre,
          decoration: const InputDecoration(
            hintText: 'Select a genre',
            filled: true,
            fillColor: AppTheme.gray11,
            border: OutlineInputBorder(
              borderRadius: AppTheme.mediumRadius,
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('All Genres')),
            ..._genres.map((genre) => DropdownMenuItem(
                  value: genre,
                  child: Text(genre),
                )),
          ],
          onChanged: (value) {
            setState(() => _selectedGenre = value);
          },
        ),
      ],
    );
  }

  Widget _buildYearFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Release Year',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Min Year',
                  filled: true,
                  fillColor: AppTheme.gray11,
                  border: OutlineInputBorder(
                    borderRadius: AppTheme.mediumRadius,
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => _minYear = int.tryParse(value));
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Max Year',
                  filled: true,
                  fillColor: AppTheme.gray11,
                  border: OutlineInputBorder(
                    borderRadius: AppTheme.mediumRadius,
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() => _maxYear = int.tryParse(value));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minimum Rating',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _minRating ?? 0.0,
                min: 0.0,
                max: 5.0,
                divisions: 10,
                label: _minRating?.toStringAsFixed(1) ?? '0.0',
                activeColor: AppTheme.accentBlue,
                onChanged: (value) {
                  setState(() => _minRating = value);
                },
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${(_minRating ?? 0.0).toStringAsFixed(1)} ⭐',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSortOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _sortBy,
          decoration: const InputDecoration(
            hintText: 'Select sort option',
            filled: true,
            fillColor: AppTheme.gray11,
            border: OutlineInputBorder(
              borderRadius: AppTheme.mediumRadius,
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Default')),
            ..._sortOptions.map((option) => DropdownMenuItem(
                  value: option,
                  child: Text(_getSortLabel(option)),
                )),
          ],
          onChanged: (value) {
            setState(() => _sortBy = value);
          },
        ),
        if (_sortBy != null) ...[
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Ascending Order'),
            value: _sortAscending,
            activeColor: AppTheme.accentBlue,
            onChanged: (value) {
              setState(() => _sortAscending = value);
            },
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _clearFilters,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: AppTheme.textSecondaryColor),
            ),
            child: const Text('Clear All'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _applyFilters,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Apply Filters'),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.accentBlue.withOpacity(0.3),
      checkmarkColor: AppTheme.accentBlue,
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'title':
        return 'Title';
      case 'dateAdded':
        return 'Date Added';
      case 'rating':
        return 'Rating';
      case 'year':
        return 'Release Year';
      default:
        return sortBy;
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _selectedType = null;
      _selectedStatus = null;
      _selectedGenre = null;
      _minYear = null;
      _maxYear = null;
      _minRating = null;
      _sortBy = null;
      _sortAscending = true;
    });
    context.read<LibraryBloc>().add(const ClearFiltersEvent());
    Navigator.pop(context);
  }

  void _applyFilters() {
    context.read<LibraryBloc>().add(
          ApplyAdvancedFiltersEvent(
            type: _selectedType,
            status: _selectedStatus,
            genre: _selectedGenre,
            minYear: _minYear,
            maxYear: _maxYear,
            minRating: _minRating,
            searchQuery: _searchController.text.isEmpty ? null : _searchController.text,
            sortBy: _sortBy,
            sortAscending: _sortAscending,
          ),
        );
    Navigator.pop(context);
  }
}

