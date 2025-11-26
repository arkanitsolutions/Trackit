import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';
import '../bloc/lists_state.dart';

class AddToListDialog extends StatelessWidget {
  final String bookId;
  final String bookTitle;

  const AddToListDialog({
    super.key,
    required this.bookId,
    required this.bookTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ListsBloc>()..add(const LoadListsEvent()),
      child: _AddToListDialogView(bookId: bookId, bookTitle: bookTitle),
    );
  }
}

class _AddToListDialogView extends StatelessWidget {
  final String bookId;
  final String bookTitle;

  const _AddToListDialogView({
    required this.bookId,
    required this.bookTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.charcoal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: BlocConsumer<ListsBloc, ListsState>(
        listener: (context, state) {
          if (state is BookAddedToList) {
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Added "$bookTitle" to list!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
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
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add to List',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Select a list to add "$bookTitle" to:',
                  style: TextStyle(
                    color: AppTheme.gray11.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                
                if (state is ListsLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: AppTheme.accentBlue,
                      ),
                    ),
                  )
                else if (state is ListsLoaded)
                  if (state.lists.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.playlist_add,
                              size: 48,
                              color: AppTheme.gray11.withOpacity(0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No lists yet',
                              style: TextStyle(
                                color: AppTheme.gray11.withOpacity(0.6),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create a list first',
                              style: TextStyle(
                                color: AppTheme.gray11.withOpacity(0.4),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: state.lists.length,
                        itemBuilder: (context, index) {
                          final list = state.lists[index];
                          final isBookInList = list.bookIds.contains(bookId);
                          final color = _parseColor(list.colorHex);
                          final icon = _parseIcon(list.iconName);

                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                icon,
                                color: color,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              list.name,
                              style: const TextStyle(
                                color: AppTheme.pureWhite,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${list.bookCount} ${list.bookCount == 1 ? 'book' : 'books'}',
                              style: TextStyle(
                                color: AppTheme.gray11.withOpacity(0.5),
                                fontSize: 12,
                              ),
                            ),
                            trailing: isBookInList
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.successColor,
                                  )
                                : const Icon(
                                    Icons.add_circle_outline,
                                    color: AppTheme.accentBlue,
                                  ),
                            onTap: isBookInList
                                ? null
                                : () {
                                    context.read<ListsBloc>().add(
                                          AddBookToListEvent(list.id, bookId),
                                        );
                                  },
                          );
                        },
                      ),
                    ),
                
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Close',
                        style: TextStyle(color: AppTheme.gray11),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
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
}

