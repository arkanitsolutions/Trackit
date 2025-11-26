import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/lists_bloc.dart';
import '../bloc/lists_event.dart';
import '../bloc/lists_state.dart';
import '../widgets/create_list_dialog.dart';
import '../widgets/list_card.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ListsBloc>()..add(const LoadListsEvent()),
      child: const _ListsView(),
    );
  }
}

class _ListsView extends StatelessWidget {
  const _ListsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      appBar: AppBar(
        title: const Text(
          'My Lists',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: AppTheme.deepCharcoal,
        elevation: 0,
      ),
      body: BlocConsumer<ListsBloc, ListsState>(
        listener: (context, state) {
          if (state is ListCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('List created successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            context.read<ListsBloc>().add(const LoadListsEvent());
          } else if (state is ListDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('List deleted successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            context.read<ListsBloc>().add(const LoadListsEvent());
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

          if (state is ListsLoaded) {
            if (state.lists.isEmpty) {
              return _buildEmptyState(context);
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.lists.length,
              itemBuilder: (context, index) {
                final list = state.lists[index];
                return ListCard(
                  list: list,
                  onTap: () {
                    context.push('${AppRouter.lists}/${list.id}');
                  },
                  onDelete: () {
                    _showDeleteConfirmation(context, list.id, list.name);
                  },
                );
              },
            );
          }

          return _buildEmptyState(context);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateListDialog(context),
        backgroundColor: AppTheme.accentBlue,
        icon: const Icon(Icons.add, color: AppTheme.pureWhite),
        label: const Text(
          'New List',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.playlist_add,
            size: 80,
            color: AppTheme.gray11.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No Lists Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.gray11.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a list to organize your books',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.gray11.withOpacity(0.4),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateListDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create Your First List'),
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

  void _showCreateListDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ListsBloc>(),
        child: const CreateListDialog(),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String listId, String listName) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text(
          'Delete List',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        content: Text(
          'Are you sure you want to delete "$listName"? This action cannot be undone.',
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
              context.read<ListsBloc>().add(DeleteListEvent(listId));
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }
}

