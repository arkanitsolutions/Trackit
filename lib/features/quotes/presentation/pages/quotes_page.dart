import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_event.dart';
import '../bloc/quotes_state.dart';
import '../widgets/quote_card.dart';

class QuotesPage extends StatelessWidget {
  const QuotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QuotesBloc>()..add(LoadAllQuotes()),
      child: const _QuotesPageContent(),
    );
  }
}

class _QuotesPageContent extends StatefulWidget {
  const _QuotesPageContent();

  @override
  State<_QuotesPageContent> createState() => _QuotesPageContentState();
}

class _QuotesPageContentState extends State<_QuotesPageContent> {
  String _filter = 'all'; // all, favorites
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
        backgroundColor: AppTheme.charcoal,
        title: const Text('Quotes & Highlights'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filter = value);
              if (value == 'all') {
                context.read<QuotesBloc>().add(LoadAllQuotes());
              } else if (value == 'favorites') {
                context.read<QuotesBloc>().add(LoadFavoriteQuotes());
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Quotes')),
              const PopupMenuItem(value: 'favorites', child: Text('Favorites')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppTheme.pureWhite),
              decoration: InputDecoration(
                hintText: 'Search quotes...',
                hintStyle: const TextStyle(color: AppTheme.slateGray),
                prefixIcon: const Icon(Icons.search, color: AppTheme.slateGray),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.slateGray),
                        onPressed: () {
                          _searchController.clear();
                          context.read<QuotesBloc>().add(LoadAllQuotes());
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.charcoal,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                if (value.isEmpty) {
                  context.read<QuotesBloc>().add(LoadAllQuotes());
                } else {
                  context.read<QuotesBloc>().add(SearchQuotes(value));
                }
              },
            ),
          ),

          // Quotes list
          Expanded(
            child: BlocBuilder<QuotesBloc, QuotesState>(
              builder: (context, state) {
                if (state is QuotesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.accentBlue),
                  );
                }

                if (state is QuotesError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                        const SizedBox(height: 16),
                        Text(
                          state.message,
                          style: const TextStyle(color: AppTheme.paleGray),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                if (state is QuotesLoaded) {
                  if (state.quotes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.format_quote,
                            size: 64,
                            color: AppTheme.slateGray.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _filter == 'favorites'
                                ? 'No favorite quotes yet'
                                : 'No quotes yet',
                            style: const TextStyle(
                              color: AppTheme.paleGray,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Add quotes from your books',
                            style: TextStyle(
                              color: AppTheme.slateGray,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.quotes.length,
                    itemBuilder: (context, index) {
                      final quote = state.quotes[index];
                      return QuoteCard(
                        quote: quote,
                        onDelete: () {
                          _showDeleteConfirmation(context, quote.id);
                        },
                        onToggleFavorite: () {
                          context.read<QuotesBloc>().add(ToggleFavorite(quote));
                        },
                        onEdit: () {
                          context.push('/quotes/create', extra: quote);
                        },
                      );
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/quotes/create');
        },
        backgroundColor: AppTheme.accentBlue,
        icon: const Icon(Icons.add),
        label: const Text('Add Quote'),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String quoteId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text('Delete Quote', style: TextStyle(color: AppTheme.pureWhite)),
        content: const Text(
          'Are you sure you want to delete this quote?',
          style: TextStyle(color: AppTheme.paleGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.slateGray)),
          ),
          TextButton(
            onPressed: () {
              context.read<QuotesBloc>().add(DeleteQuote(quoteId));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}

