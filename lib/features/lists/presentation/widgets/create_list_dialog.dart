import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book_list.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';

class CreateListDialog extends StatefulWidget {
  final BookList? existingList;

  const CreateListDialog({super.key, this.existingList});

  @override
  State<CreateListDialog> createState() => _CreateListDialogState();
}

class _CreateListDialogState extends State<CreateListDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedColor = '#4A9EFF'; // Default blue
  String _selectedIcon = 'list';

  final List<Map<String, dynamic>> _colorOptions = [
    {'name': 'Blue', 'hex': '#4A9EFF'},
    {'name': 'Purple', 'hex': '#8B7FFF'},
    {'name': 'Teal', 'hex': '#4ECDC4'},
    {'name': 'Pink', 'hex': '#FF6B9D'},
    {'name': 'Gold', 'hex': '#FFD700'},
    {'name': 'Green', 'hex': '#4CAF50'},
    {'name': 'Orange', 'hex': '#FF9800'},
    {'name': 'Red', 'hex': '#F44336'},
  ];

  final List<Map<String, dynamic>> _iconOptions = [
    {'name': 'List', 'icon': 'list'},
    {'name': 'Favorite', 'icon': 'favorite'},
    {'name': 'Star', 'icon': 'star'},
    {'name': 'Bookmark', 'icon': 'bookmark'},
    {'name': 'Library', 'icon': 'library_books'},
    {'name': 'Stories', 'icon': 'auto_stories'},
    {'name': 'Book', 'icon': 'menu_book'},
    {'name': 'Collection', 'icon': 'collections_bookmark'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingList != null) {
      _nameController.text = widget.existingList!.name;
      _descriptionController.text = widget.existingList!.description;
      _selectedColor = widget.existingList!.colorHex;
      _selectedIcon = widget.existingList!.iconName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingList != null;

    return Dialog(
      backgroundColor: AppTheme.charcoal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit List' : 'Create New List',
                  style: const TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Name field
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: InputDecoration(
                    labelText: 'List Name',
                    labelStyle: TextStyle(color: AppTheme.gray11.withOpacity(0.7)),
                    hintText: 'e.g., Favorites, To Read Next',
                    hintStyle: TextStyle(color: AppTheme.gray11.withOpacity(0.3)),
                    filled: true,
                    fillColor: AppTheme.deepCharcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a list name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Description field
                TextFormField(
                  controller: _descriptionController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    labelStyle: TextStyle(color: AppTheme.gray11.withOpacity(0.7)),
                    hintText: 'Add a description for this list',
                    hintStyle: TextStyle(color: AppTheme.gray11.withOpacity(0.3)),
                    filled: true,
                    fillColor: AppTheme.deepCharcoal,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Color selection
                Text(
                  'Color',
                  style: TextStyle(
                    color: AppTheme.gray11.withOpacity(0.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _colorOptions.map((colorOption) {
                    final color = Color(int.parse(colorOption['hex'].replaceFirst('#', '0xFF')));
                    final isSelected = _selectedColor == colorOption['hex'];
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColor = colorOption['hex'];
                        });
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.pureWhite : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: AppTheme.pureWhite, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                
                // Icon selection
                Text(
                  'Icon',
                  style: TextStyle(
                    color: AppTheme.gray11.withOpacity(0.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _iconOptions.map((iconOption) {
                    final isSelected = _selectedIcon == iconOption['icon'];
                    final color = Color(int.parse(_selectedColor.replaceFirst('#', '0xFF')));
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedIcon = iconOption['icon'];
                        });
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.2) : AppTheme.deepCharcoal,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? color : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _getIconData(iconOption['icon']),
                          color: isSelected ? color : AppTheme.gray11.withOpacity(0.5),
                          size: 24,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 32),
                
                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppTheme.gray11),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentBlue,
                        foregroundColor: AppTheme.pureWhite,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: Text(isEditing ? 'Update' : 'Create'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'favorite':
        return Icons.favorite;
      case 'star':
        return Icons.star;
      case 'bookmark':
        return Icons.bookmark;
      case 'library_books':
        return Icons.library_books;
      case 'auto_stories':
        return Icons.auto_stories;
      case 'menu_book':
        return Icons.menu_book;
      case 'collections_bookmark':
        return Icons.collections_bookmark;
      default:
        return Icons.list;
    }
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final list = BookList(
        id: widget.existingList?.id ?? const Uuid().v4(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        bookIds: widget.existingList?.bookIds ?? [],
        createdAt: widget.existingList?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        colorHex: _selectedColor,
        iconName: _selectedIcon,
      );

      if (widget.existingList != null) {
        context.read<ListsBloc>().add(UpdateListEvent(list));
      } else {
        context.read<ListsBloc>().add(CreateListEvent(list));
      }

      Navigator.of(context).pop();
    }
  }
}

