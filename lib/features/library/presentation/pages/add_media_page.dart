import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/add_media_bloc.dart';
import '../bloc/add_media_event.dart';
import '../bloc/add_media_state.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';
import '../widgets/media_card.dart';
import 'create_custom_media_page.dart';

class AddMediaPage extends StatelessWidget {
  const AddMediaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AddMediaBloc>(),
      child: const AddMediaView(),
    );
  }
}

class AddMediaView extends StatefulWidget {
  const AddMediaView({super.key});

  @override
  State<AddMediaView> createState() => _AddMediaViewState();
}

class _AddMediaViewState extends State<AddMediaView> {
  final _searchController = TextEditingController();
  String _selectedType = 'book';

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
        title: const Text('Add Media'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Premium Search Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.richBlack,
                  AppTheme.deepCharcoal,
                ],
              ),
            ),
            child: Column(
              children: [
                // Segmented Button with Premium Style
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.charcoal,
                    borderRadius: AppTheme.mediumRadius,
                    border: Border.all(
                      color: AppTheme.slateGray.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'book',
                          label: Text('Books'),
                          icon: Icon(Icons.menu_book_rounded),
                        ),
                        ButtonSegment(
                          value: 'movie',
                          label: Text('Movies'),
                          icon: Icon(Icons.movie_rounded),
                        ),
                        ButtonSegment(
                          value: 'tv_series',
                          label: Text('TV'),
                          icon: Icon(Icons.tv_rounded),
                        ),
                        ButtonSegment(
                          value: 'video_game',
                          label: Text('Games'),
                          icon: Icon(Icons.videogame_asset_rounded),
                        ),
                        ButtonSegment(
                          value: 'audiobook',
                          label: Text('Audio'),
                          icon: Icon(Icons.headphones_rounded),
                        ),
                      ],
                      selected: {_selectedType},
                      onSelectionChanged: (Set<String> newSelection) {
                        setState(() {
                          _selectedType = newSelection.first;
                        });
                        context.read<AddMediaBloc>().add(const ClearSearchEvent());
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith<Color>(
                          (Set<WidgetState> states) {
                            if (states.contains(WidgetState.selected)) {
                              return AppTheme.accentBlue;
                            }
                            return Colors.transparent;
                          },
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith<Color>(
                          (Set<WidgetState> states) {
                            if (states.contains(WidgetState.selected)) {
                              return AppTheme.pureWhite;
                            }
                            return AppTheme.textSecondaryColor;
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Premium Search Field
                Container(
                  decoration: BoxDecoration(
                    borderRadius: AppTheme.mediumRadius,
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(
                      color: AppTheme.textPrimaryColor,
                      fontSize: 16,
                    ),
                    decoration: InputDecoration(
                      hintText: _selectedType == 'book'
                          ? 'Search by title or ISBN...'
                          : 'Search by title...',
                      hintStyle: const TextStyle(
                        color: AppTheme.textTertiaryColor,
                        fontSize: 16,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.accentBlue,
                        size: 24,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(
                                Icons.clear_rounded,
                                color: AppTheme.textSecondaryColor,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                                context.read<AddMediaBloc>().add(const ClearSearchEvent());
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppTheme.darkGray,
                      border: OutlineInputBorder(
                        borderRadius: AppTheme.mediumRadius,
                        borderSide: BorderSide(
                          color: AppTheme.slateGray.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppTheme.mediumRadius,
                        borderSide: BorderSide(
                          color: AppTheme.slateGray.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderRadius: AppTheme.mediumRadius,
                        borderSide: BorderSide(
                          color: AppTheme.accentBlue,
                          width: 2,
                        ),
                      ),
                    ),
                    onSubmitted: _performSearch,
                    onChanged: (value) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 16),
                // Premium Search Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _performSearch(_searchController.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentBlue,
                      foregroundColor: AppTheme.pureWhite,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppTheme.mediumRadius,
                      ),
                      elevation: 0,
                      shadowColor: AppTheme.accentBlue.withOpacity(0.3),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Search',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Divider with "OR"
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: AppTheme.slateGray.withOpacity(0.3),
                        thickness: 1,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          color: AppTheme.textTertiaryColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: AppTheme.slateGray.withOpacity(0.3),
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Upload Audiobook Button (only for audiobook type)
                if (_selectedType == 'audiobook')
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.push(AppRouter.addAudiobook),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentBlue,
                        foregroundColor: AppTheme.pureWhite,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppTheme.mediumRadius,
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.upload_file, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Upload Audio Files',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_selectedType == 'audiobook') const SizedBox(height: 12),
                // Create Custom Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider.value(
                            value: context.read<AddMediaBloc>(),
                            child: BlocProvider.value(
                              value: context.read<LibraryBloc>(),
                              child: CreateCustomMediaPage(mediaType: _selectedType),
                            ),
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppTheme.mediumRadius,
                      ),
                      side: const BorderSide(
                        color: AppTheme.accentBlue,
                        width: 2,
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline_rounded, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Create Custom',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Results Area
          Expanded(
            child: BlocBuilder<AddMediaBloc, AddMediaState>(
              builder: (context, state) {
                if (state is AddMediaSearching) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.accentBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Searching...',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                        ),
                      ],
                    ),
                  );
                } else if (state is AddMediaSearchResults) {
                  if (state.results.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppTheme.charcoal,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.slateGray.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.search_off_rounded,
                              size: 64,
                              color: AppTheme.textTertiaryColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No results found',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.textPrimaryColor,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try a different search term',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.textSecondaryColor,
                                ),
                          ),
                        ],
                      ),
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: state.results.length,
                    itemBuilder: (context, index) {
                      return MediaCard(
                        item: state.results[index],
                        onTap: () => _showAddDialog(context, state.results[index]),
                      );
                    },
                  );
                } else if (state is AddMediaError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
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
                            'Search Error',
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
                          if (state.message.contains('API') || state.message.contains('key'))
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.charcoal,
                                borderRadius: AppTheme.mediumRadius,
                                border: Border.all(
                                  color: AppTheme.slateGray.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline_rounded,
                                        size: 20,
                                        color: AppTheme.infoColor,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'API Key Required',
                                        style: TextStyle(
                                          color: AppTheme.infoColor,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _selectedType == 'movie'
                                        ? 'To search movies, you need a TMDB API key.\nAdd it in lib/core/utils/constants.dart'
                                        : 'To search books, you can optionally add a Google Books API key.\nAdd it in lib/core/utils/constants.dart',
                                    style: const TextStyle(
                                      color: AppTheme.textSecondaryColor,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        ),
                      ),
                    ),
                  );
                }
                // Initial state
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          gradient: AppTheme.cardGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.slateGray.withOpacity(0.3),
                            width: 2,
                          ),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: Icon(
                          _selectedType == 'book'
                              ? Icons.menu_book_rounded
                              : Icons.movie_rounded,
                          size: 72,
                          color: AppTheme.accentBlue,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Search for ${_selectedType}s',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppTheme.textPrimaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter a title${_selectedType == 'book' ? ' or ISBN' : ''} to get started',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondaryColor,
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _performSearch(String query) {
    if (query.isEmpty) return;

    final bloc = context.read<AddMediaBloc>();

    if (_selectedType == 'book') {
      // Check if it's an ISBN (numeric, 10 or 13 digits)
      final isISBN = RegExp(r'^\d{10}(\d{3})?$').hasMatch(query.replaceAll('-', ''));
      if (isISBN) {
        bloc.add(SearchBookByISBNEvent(query));
      } else {
        bloc.add(SearchBooksEvent(query));
      }
    } else if (_selectedType == 'movie') {
      bloc.add(SearchMoviesEvent(query));
    } else if (_selectedType == 'tv_series') {
      bloc.add(SearchTvSeriesEvent(query));
    } else if (_selectedType == 'video_game') {
      bloc.add(SearchGamesEvent(query));
    } else {
      // audiobook - treat as movie for now
      bloc.add(SearchMoviesEvent(query));
    }
  }

  void _showAddDialog(BuildContext context, item) {
    showDialog(
      context: context,
      barrierColor: AppTheme.pureBlack.withOpacity(0.7),
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.largeRadius,
          side: BorderSide(
            color: AppTheme.slateGray.withOpacity(0.3),
            width: 1,
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue.withOpacity(0.1),
                borderRadius: AppTheme.smallRadius,
              ),
              child: const Icon(
                Icons.add_circle_outline_rounded,
                color: AppTheme.accentBlue,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Add to Library',
                style: TextStyle(
                  color: AppTheme.textPrimaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add this $_selectedType to your library?',
              style: const TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkGray,
                borderRadius: AppTheme.mediumRadius,
                border: Border.all(
                  color: AppTheme.slateGray.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  if (item.coverUrl != null)
                    ClipRRect(
                      borderRadius: AppTheme.smallRadius,
                      child: Image.network(
                        item.coverUrl!,
                        width: 40,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 40,
                            height: 60,
                            color: AppTheme.mediumGray,
                            child: const Icon(
                              Icons.image_not_supported_rounded,
                              size: 20,
                              color: AppTheme.textTertiaryColor,
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            color: AppTheme.textPrimaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.author != null || item.director != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            item.author ?? item.director ?? '',
                            style: const TextStyle(
                              color: AppTheme.textTertiaryColor,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.textSecondaryColor,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Add to library
              context.read<LibraryBloc>().add(AddMediaItemEvent(item));
              Navigator.of(dialogContext).pop();
              context.pop(); // Go back to library

              // Show premium snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Added "${item.title}" to library',
                          style: const TextStyle(
                            color: AppTheme.textPrimaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppTheme.charcoal,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppTheme.mediumRadius,
                    side: BorderSide(
                      color: AppTheme.successColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentBlue,
              foregroundColor: AppTheme.pureWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: const RoundedRectangleBorder(
                borderRadius: AppTheme.mediumRadius,
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, size: 18),
                SizedBox(width: 8),
                Text('Add to Library'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

