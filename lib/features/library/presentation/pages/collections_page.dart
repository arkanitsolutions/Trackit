import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/collection.dart';
import 'package:uuid/uuid.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key});

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage> {
  // For now, use local state. In production, this would use a BLoC/repository
  final List<Collection> _collections = [];
  
  @override
  void initState() {
    super.initState();
    _loadCollections();
  }
  
  Future<void> _loadCollections() async {
    // TODO: Load from repository
    // For now, create some sample collections
    setState(() {
      _collections.addAll([
        Collection(
          id: const Uuid().v4(),
          name: 'Favorites',
          description: 'My favorite books and movies',
          iconName: 'favorite',
          color: 'red',
          mediaItemIds: const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          sortOrder: 0,
        ),
        Collection(
          id: const Uuid().v4(),
          name: 'Summer Reading',
          description: 'Books to read this summer',
          iconName: 'wb_sunny',
          color: 'orange',
          mediaItemIds: const [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          sortOrder: 1,
        ),
      ]);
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
          'Collections',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.pureWhite),
            onPressed: _showCreateCollectionDialog,
          ),
        ],
      ),
      body: _collections.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _collections.length,
              itemBuilder: (context, index) {
                return _buildCollectionCard(_collections[index]);
              },
            ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.collections_bookmark_outlined,
            size: 80,
            color: AppTheme.darkGray,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Collections Yet',
            style: TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create collections to organize your media',
            style: TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _showCreateCollectionDialog,
            icon: const Icon(Icons.add),
            label: const Text('Create Collection'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              foregroundColor: AppTheme.pureWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCollectionCard(Collection collection) {
    final color = _getColorFromName(collection.color);
    final icon = _getIconFromName(collection.iconName);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openCollection(collection),
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        collection.name,
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (collection.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          collection.description!,
                          style: const TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        '${collection.mediaItemIds.length} items',
                        style: const TextStyle(
                          color: AppTheme.mediumGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert, color: AppTheme.lightGray),
                  onPressed: () => _showCollectionOptions(collection),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Color _getColorFromName(String? colorName) {
    switch (colorName) {
      case 'red':
        return Colors.red;
      case 'orange':
        return Colors.orange;
      case 'blue':
        return AppTheme.accentBlue;
      case 'purple':
        return AppTheme.accentPurple;
      case 'teal':
        return AppTheme.accentTeal;
      case 'gold':
        return AppTheme.accentGold;
      default:
        return AppTheme.accentBlue;
    }
  }
  
  IconData _getIconFromName(String? iconName) {
    switch (iconName) {
      case 'favorite':
        return Icons.favorite;
      case 'wb_sunny':
        return Icons.wb_sunny;
      case 'star':
        return Icons.star;
      case 'bookmark':
        return Icons.bookmark;
      case 'collections':
        return Icons.collections;
      default:
        return Icons.folder;
    }
  }
  
  void _showCreateCollectionDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedColor = 'blue';
    String selectedIcon = 'folder';
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.deepCharcoal,
          title: const Text(
            'Create Collection',
            style: TextStyle(color: AppTheme.pureWhite),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    labelStyle: TextStyle(color: AppTheme.lightGray),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppTheme.darkGray),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppTheme.accentBlue),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    labelStyle: TextStyle(color: AppTheme.lightGray),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppTheme.darkGray),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: AppTheme.accentBlue),
                    ),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.lightGray)),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                
                final newCollection = Collection(
                  id: const Uuid().v4(),
                  name: nameController.text.trim(),
                  description: descriptionController.text.trim().isEmpty
                      ? null
                      : descriptionController.text.trim(),
                  iconName: selectedIcon,
                  color: selectedColor,
                  mediaItemIds: const [],
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                  sortOrder: _collections.length,
                );
                
                setState(() {
                  _collections.add(newCollection);
                });
                
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentBlue,
                foregroundColor: AppTheme.pureWhite,
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showCollectionOptions(Collection collection) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.deepCharcoal,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.pureWhite),
              title: const Text('Edit', style: TextStyle(color: AppTheme.pureWhite)),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement edit
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: AppTheme.errorColor),
              title: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
              onTap: () {
                Navigator.pop(context);
                _deleteCollection(collection);
              },
            ),
          ],
        ),
      ),
    );
  }
  
  void _deleteCollection(Collection collection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.deepCharcoal,
        title: const Text('Delete Collection?', style: TextStyle(color: AppTheme.pureWhite)),
        content: Text(
          'Are you sure you want to delete "${collection.name}"? This action cannot be undone.',
          style: const TextStyle(color: AppTheme.lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.lightGray)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _collections.remove(collection);
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
              foregroundColor: AppTheme.pureWhite,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  void _openCollection(Collection collection) {
    // TODO: Navigate to collection details page showing all media items in this collection
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${collection.name}'),
        backgroundColor: AppTheme.deepCharcoal,
      ),
    );
  }
}

