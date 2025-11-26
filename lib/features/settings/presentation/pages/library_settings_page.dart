import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/di/injection.dart';

class LibrarySettingsPage extends StatefulWidget {
  const LibrarySettingsPage({super.key});

  @override
  State<LibrarySettingsPage> createState() => _LibrarySettingsPageState();
}

class _LibrarySettingsPageState extends State<LibrarySettingsPage> {
  final _preferencesService = getIt<PreferencesService>();
  
  String _defaultView = 'all';
  String _sortBy = 'dateAdded';
  bool _sortAscending = false;
  bool _showProgress = true;
  bool _autoMarkCompleted = true;
  bool _confirmDelete = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _preferencesService.getLibrarySettings();
    setState(() {
      _defaultView = settings['defaultView'] ?? 'all';
      _sortBy = settings['sortBy'] ?? 'dateAdded';
      _sortAscending = settings['sortAscending'] ?? false;
      _showProgress = settings['showProgress'] ?? true;
      _autoMarkCompleted = settings['autoMarkCompleted'] ?? true;
      _confirmDelete = settings['confirmDelete'] ?? true;
    });
  }

  Future<void> _saveSettings() async {
    await _preferencesService.setLibrarySettings({
      'defaultView': _defaultView,
      'sortBy': _sortBy,
      'sortAscending': _sortAscending,
      'showProgress': _showProgress,
      'autoMarkCompleted': _autoMarkCompleted,
      'confirmDelete': _confirmDelete,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Library Settings',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            'Default View',
            [
              _buildRadioTile(
                'All Media',
                'Show all books, movies, and audiobooks',
                'all',
                _defaultView,
                (value) {
                  setState(() => _defaultView = value!);
                  _saveSettings();
                },
              ),
              _buildRadioTile(
                'Books Only',
                'Show only books',
                'books',
                _defaultView,
                (value) {
                  setState(() => _defaultView = value!);
                  _saveSettings();
                },
              ),
              _buildRadioTile(
                'Movies Only',
                'Show only movies',
                'movies',
                _defaultView,
                (value) {
                  setState(() => _defaultView = value!);
                  _saveSettings();
                },
              ),
              _buildRadioTile(
                'Audiobooks Only',
                'Show only audiobooks',
                'audiobooks',
                _defaultView,
                (value) {
                  setState(() => _defaultView = value!);
                  _saveSettings();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Sorting',
            [
              _buildDropdownTile(
                'Sort By',
                _sortBy,
                {
                  'dateAdded': 'Date Added',
                  'title': 'Title',
                  'rating': 'Rating',
                  'lastAccessed': 'Last Accessed',
                },
                (value) {
                  setState(() => _sortBy = value!);
                  _saveSettings();
                },
              ),
              _buildSwitchTile(
                'Ascending Order',
                'Sort from A-Z or oldest first',
                _sortAscending,
                (value) {
                  setState(() => _sortAscending = value);
                  _saveSettings();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Behavior',
            [
              _buildSwitchTile(
                'Show Progress',
                'Display reading/watching progress',
                _showProgress,
                (value) {
                  setState(() => _showProgress = value);
                  _saveSettings();
                },
              ),
              _buildSwitchTile(
                'Auto-mark Completed',
                'Mark as completed when finished',
                _autoMarkCompleted,
                (value) {
                  setState(() => _autoMarkCompleted = value);
                  _saveSettings();
                },
              ),
              _buildSwitchTile(
                'Confirm Delete',
                'Ask before deleting items',
                _confirmDelete,
                (value) {
                  setState(() => _confirmDelete = value);
                  _saveSettings();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            boxShadow: AppTheme.shadowSoft,
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.accentBlue,
      ),
    );
  }

  Widget _buildRadioTile<T>(
    String title,
    String subtitle,
    T value,
    T groupValue,
    ValueChanged<T?> onChanged,
  ) {
    return RadioListTile<T>(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
        ),
      ),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppTheme.accentBlue,
    );
  }

  Widget _buildDropdownTile(
    String title,
    String value,
    Map<String, String> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: AppTheme.charcoal,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 14,
        ),
        underline: Container(),
        items: options.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }
}

