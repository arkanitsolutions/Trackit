import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/constants.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';
import '../bloc/library_state.dart';
import '../widgets/media_card.dart';
import '../widgets/advanced_search_sheet.dart';
import '../../domain/entities/book.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LibraryBloc>()..add(const LoadLibraryEvent()),
      child: const LibraryView(),
    );
  }
}

class LibraryView extends StatefulWidget {
  const LibraryView({super.key});

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  String? _selectedType;
  String? _selectedStatus;
  bool _showFavoritesOnly = false;
  bool _showRecentlyAdded = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'Filters',
          ),
        ),
        title: const Text(
          'AllTracker',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.playlist_play,
              color: AppTheme.accentTeal,
              size: 19,
            ),
            onPressed: () => context.push(AppRouter.lists),
            tooltip: 'Lists',
          ),
          IconButton(
            icon: const Icon(
              Icons.emoji_events_outlined,
              color: AppTheme.accentGold,
              size: 19,
            ),
            onPressed: () => context.push(AppRouter.challenges),
            tooltip: 'Challenges',
          ),
          IconButton(
            icon: const Icon(
              Icons.settings_outlined,
              color: AppTheme.gray11,
              size: 19,
            ),
            onPressed: () => context.push(AppRouter.settings),
            tooltip: 'Settings',
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.accentBlue, AppTheme.accentPurple],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentBlue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => context.push(AppRouter.addMedia),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_rounded,
                        color: AppTheme.pureWhite,
                        size: 20,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          color: AppTheme.pureWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocBuilder<LibraryBloc, LibraryState>(
              builder: (context, state) {
                if (state is LibraryLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.accentBlue,
                            ),
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'Loading your library...',
                          style: TextStyle(
                            color: AppTheme.textSecondaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (state is LibraryLoaded) {
                  if (state.items.isEmpty) {
                    return _buildEmptyState();
                  }
                  return _buildLibraryGrid(state.items);
                } else if (state is LibraryError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.errorColor.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.error_outline_rounded,
                              size: 64,
                              color: AppTheme.errorColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Oops! Something went wrong',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.textPrimaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            state.message,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondaryColor,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.read<LibraryBloc>().add(
                                    LoadLibraryEvent(
                                      filterType: _selectedType,
                                      filterStatus: _selectedStatus,
                                    ),
                                  );
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentBlue,
                              foregroundColor: AppTheme.pureWhite,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTestBook(context),
        backgroundColor: AppTheme.successColor,
        icon: const Icon(Icons.book, color: AppTheme.pureWhite),
        label: const Text(
          'Add Test Book',
          style: TextStyle(color: AppTheme.pureWhite, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _addTestBook(BuildContext context) async {
    const uuid = Uuid();

    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adding Pride and Prejudice...'),
          duration: Duration(seconds: 2),
        ),
      );

      // Copy EPUB from assets to app directory
      final appDir = await getApplicationDocumentsDirectory();
      final epubFile = File('${appDir.path}/pride_and_prejudice.epub');

      if (!await epubFile.exists()) {
        final byteData = await rootBundle.load('assets/sample_books/pride_and_prejudice.epub');
        await epubFile.writeAsBytes(byteData.buffer.asUint8List());
      }

      final epubPath = epubFile.path;
      final bookId = uuid.v4();

      final testBook = Book(
        id: bookId,
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        description: 'A classic novel of manners, marriage, and morality in Georgian England. Follow Elizabeth Bennet as she navigates issues of morality, education, and marriage in the society of the landed gentry of early 19th-century England.',
        coverUrl: 'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg',
        addedDate: DateTime.now(),
        status: 'todo',
        rating: 4.5,
        tags: const ['Classic', 'Romance', 'Literature', 'Test Book'],
        pageCount: 432,
        publisher: 'Project Gutenberg',
        publishedDate: DateTime(1813, 1, 28),
        language: 'en',
        categories: const ['Fiction', 'Romance', 'Classic Literature'],
        filePath: epubPath,
        isbn: '9780141439518',
      );

      if (context.mounted) {
        context.read<LibraryBloc>().add(AddMediaItemEvent(testBook));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Pride and Prejudice added! Tap it to test progress tracking.'),
            backgroundColor: AppTheme.successColor,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error: $e'),
            backgroundColor: AppTheme.errorColor,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search library...',
                hintStyle: const TextStyle(color: AppTheme.textTertiaryColor),
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.accentBlue),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, color: AppTheme.textSecondaryColor),
                        onPressed: () {
                          _searchController.clear();
                          context.read<LibraryBloc>().add(const ClearFiltersEvent());
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.gray11,
                border: const OutlineInputBorder(
                  borderRadius: AppTheme.mediumRadius,
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (value) {
                setState(() {});
                if (value.isEmpty) {
                  context.read<LibraryBloc>().add(const ClearFiltersEvent());
                }
              },
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  context.read<LibraryBloc>().add(SearchLibraryEvent(value));
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => BlocProvider.value(
                  value: context.read<LibraryBloc>(),
                  child: const AdvancedSearchSheet(),
                ),
              );
            },
            icon: const Icon(Icons.tune_rounded),
            color: AppTheme.accentBlue,
            style: IconButton.styleFrom(
              backgroundColor: AppTheme.gray11,
              padding: const EdgeInsets.all(14),
            ),
            tooltip: 'Advanced Search',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppTheme.deepCharcoal,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drawer Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.accentBlue, AppTheme.accentPurple],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.filter_list_rounded,
                      size: 24,
                      color: AppTheme.pureWhite,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.textPrimaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: AppTheme.gray11),
              const SizedBox(height: 16),

              // Filter by Type
              Text(
                'Filter by Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedType == null,
                    onSelected: (selected) {
                      setState(() => _selectedType = null);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('Books'),
                    selected: _selectedType == MediaType.book,
                    onSelected: (selected) {
                      setState(() => _selectedType = MediaType.book);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('Movies'),
                    selected: _selectedType == MediaType.movie,
                    onSelected: (selected) {
                      setState(() => _selectedType = MediaType.movie);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('TV Series'),
                    selected: _selectedType == MediaType.tvSeries,
                    onSelected: (selected) {
                      setState(() => _selectedType = MediaType.tvSeries);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('Video Games'),
                    selected: _selectedType == MediaType.videoGame,
                    onSelected: (selected) {
                      setState(() => _selectedType = MediaType.videoGame);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('Audiobooks'),
                    selected: _selectedType == MediaType.audiobook,
                    onSelected: (selected) {
                      setState(() => _selectedType = MediaType.audiobook);
                      _applyFilters();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: AppTheme.gray11),
              const SizedBox(height: 16),

              // Filter by Status
              Text(
                'Filter by Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedStatus == null,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = null);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('To Do'),
                    selected: _selectedStatus == MediaStatus.todo,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = MediaStatus.todo);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('In Progress'),
                    selected: _selectedStatus == MediaStatus.inProgress,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = MediaStatus.inProgress);
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Text('Done'),
                    selected: _selectedStatus == MediaStatus.done,
                    onSelected: (selected) {
                      setState(() => _selectedStatus = MediaStatus.done);
                      _applyFilters();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: AppTheme.gray11),
              const SizedBox(height: 16),

              // Quick Filters
              Text(
                'Quick Filters',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    label: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 16, color: AppTheme.accentGold),
                        SizedBox(width: 4),
                        Text('Favorites'),
                      ],
                    ),
                    selected: _showFavoritesOnly,
                    onSelected: (selected) {
                      setState(() {
                        _showFavoritesOnly = selected;
                        if (selected) _showRecentlyAdded = false;
                      });
                      _applyFilters();
                    },
                  ),
                  FilterChip(
                    label: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.new_releases, size: 16, color: AppTheme.accentBlue),
                        SizedBox(width: 4),
                        Text('Recently Added'),
                      ],
                    ),
                    selected: _showRecentlyAdded,
                    onSelected: (selected) {
                      setState(() {
                        _showRecentlyAdded = selected;
                        if (selected) _showFavoritesOnly = false;
                      });
                      _applyFilters();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Clear All Filters Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedType = null;
                      _selectedStatus = null;
                      _showFavoritesOnly = false;
                      _showRecentlyAdded = false;
                    });
                    _applyFilters();
                    Navigator.of(context).pop(); // Close drawer
                  },
                  icon: const Icon(Icons.clear_all_rounded),
                  label: const Text('Clear All Filters'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentBlue,
                    side: const BorderSide(color: AppTheme.accentBlue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applyFilters() {
    context.read<LibraryBloc>().add(
          LoadLibraryEvent(
            filterType: _selectedType,
            filterStatus: _selectedStatus,
          ),
        );
  }

  Widget _buildLibraryGrid(List items) {
    // Apply client-side filters
    var filteredItems = items;

    if (_showFavoritesOnly) {
      filteredItems = filteredItems.where((item) => (item.rating ?? 0) >= 4.5).toList();
    }

    if (_showRecentlyAdded) {
      filteredItems = List.from(filteredItems)
        ..sort((a, b) => b.addedDate.compareTo(a.addedDate));
      // Show only items added in the last 30 days
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      filteredItems = filteredItems.where((item) => item.addedDate.isAfter(thirtyDaysAgo)).toList();
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<LibraryBloc>().add(
              LoadLibraryEvent(
                filterType: _selectedType,
                filterStatus: _selectedStatus,
              ),
            );
        await Future.delayed(const Duration(milliseconds: 500));
      },
      color: AppTheme.accentBlue,
      backgroundColor: AppTheme.charcoal,
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: filteredItems.length,
        itemBuilder: (context, index) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 300 + (index * 50)),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: MediaCard(
              item: filteredItems[index],
              onTap: () {
                context.push(
                  AppRouter.mediaDetails.replaceAll(':id', filteredItems[index].id),
                );
              },
              onEdit: () {
                // Navigate to media details page (which has edit functionality)
                context.push(
                  AppRouter.mediaDetails.replaceAll(':id', filteredItems[index].id),
                );
              },
              onDelete: () {
                // Delete the media item
                context.read<LibraryBloc>().add(
                  DeleteMediaItemEvent(filteredItems[index].id),
                );

                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${filteredItems[index].title} deleted'),
                    backgroundColor: AppTheme.successColor,
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.charcoal,
                    AppTheme.darkGray,
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.slateGray.withOpacity(0.3),
                  width: 2,
                ),
                boxShadow: AppTheme.softShadow,
              ),
              child: const Icon(
                Icons.library_books_rounded,
                size: 72,
                color: AppTheme.accentBlue,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Your Library is Empty',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimaryColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start tracking your favorite books,\nmovies, and audiobooks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accentBlue, AppTheme.accentPurple],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: () => context.push(AppRouter.addMedia),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Add Your First Media'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppTheme.pureWhite,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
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
}

