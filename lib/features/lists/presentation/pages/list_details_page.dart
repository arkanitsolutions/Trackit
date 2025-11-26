import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../library/presentation/bloc/library_bloc.dart';
import '../../../library/presentation/bloc/library_event.dart';
import '../../../library/presentation/bloc/library_state.dart';
import '../../../library/presentation/widgets/media_card.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';
import '../bloc/lists_state.dart';
import '../widgets/create_list_dialog.dart';

class ListDetailsPage extends StatelessWidget {
  final String listId;

  const ListDetailsPage({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<ListsBloc>()..add(LoadListByIdEvent(listId)),
        ),
        BlocProvider(
          create: (context) => getIt<LibraryBloc>()..add(const LoadLibraryEvent()),
        ),
      ],
      child: const _ListDetailsView(),
    );
  }
}

class _ListDetailsView extends StatelessWidget {
  const _ListDetailsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      body: BlocConsumer<ListsBloc, ListsState>(
        listener: (context, state) {
          if (state is BookAddedToList) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Book added to list!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            // Reload list
            final listId = (context.read<ListsBloc>().state as ListDetailsLoaded).list.id;
            context.read<ListsBloc>().add(LoadListByIdEvent(listId));
          } else if (state is BookRemovedFromList) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Book removed from list!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            // Reload list
            final listId = (context.read<ListsBloc>().state as ListDetailsLoaded).list.id;
            context.read<ListsBloc>().add(LoadListByIdEvent(listId));
          } else if (state is ListUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('List updated successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            // Reload list
            final listId = (context.read<ListsBloc>().state as ListDetailsLoaded).list.id;
            context.read<ListsBloc>().add(LoadListByIdEvent(listId));
          } else if (state is ListsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ListsLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.accentBlue,
              ),
            );
          }

          if (state is ListDetailsLoaded) {
            final list = state.list;
            final color = _parseColor(list.colorHex);
            final icon = _parseIcon(list.iconName);

            return CustomScrollView(
              slivers: [
                // App bar with list info
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: AppTheme.deepCharcoal,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      list.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            color.withOpacity(0.3),
                            AppTheme.deepCharcoal,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          size: 80,
                          color: color.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _showEditListDialog(context, list),
                    ),
                  ],
                ),

                // List description
                if (list.description.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        list.description,
                        style: TextStyle(
                          color: AppTheme.gray11.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                // Book count
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '${list.bookCount} ${list.bookCount == 1 ? 'book' : 'books'}',
                      style: TextStyle(
                        color: AppTheme.gray11.withOpacity(0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                // Books in list
                BlocBuilder<LibraryBloc, LibraryState>(
                  builder: (context, libraryState) {
                    if (libraryState is LibraryLoaded) {
                      final booksInList = libraryState.items
                          .where((item) => list.bookIds.contains(item.id))
                          .toList();

                      if (booksInList.isEmpty) {
                        return SliverFillRemaining(
                          child: _buildEmptyState(context),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.all(16),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final book = booksInList[index];
                              return GestureDetector(
                                onLongPress: () {
                                  _showRemoveBookDialog(context, list.id, book.id, book.title);
                                },
                                child: MediaCard(
                                  item: book,
                                  onTap: () {
                                    context.push('${AppRouter.library}/${book.id}');
                                  },
                                ),
                              );
                            },
                            childCount: booksInList.length,
                          ),
                        ),
                      );
                    }

                    return const SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.accentBlue,
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          }

          return const Center(
            child: Text(
              'List not found',
              style: TextStyle(color: AppTheme.gray11),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.book_outlined,
            size: 80,
            color: AppTheme.gray11.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Books in This List',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.gray11.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add books from the library',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.gray11.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return AppTheme.accentBlue;
    }
  }

  IconData _parseIcon(String iconName) {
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
      case 'local_library':
        return Icons.local_library;
      case 'collections_bookmark':
        return Icons.collections_bookmark;
      default:
        return Icons.list;
    }
  }

  void _showEditListDialog(BuildContext context, list) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ListsBloc>(),
        child: CreateListDialog(existingList: list),
      ),
    );
  }

  void _showRemoveBookDialog(BuildContext context, String listId, String bookId, String bookTitle) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text(
          'Remove Book',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        content: Text(
          'Remove "$bookTitle" from this list?',
          style: const TextStyle(color: AppTheme.gray11),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.gray11),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<ListsBloc>().add(RemoveBookFromListEvent(listId, bookId));
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Remove',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}

