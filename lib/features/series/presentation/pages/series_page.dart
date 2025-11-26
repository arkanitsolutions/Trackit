import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/series_bloc.dart';
import '../bloc/series_event.dart';
import '../bloc/series_state.dart';
import '../widgets/series_card.dart';

class SeriesPage extends StatelessWidget {
  const SeriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SeriesBloc>()..add(LoadAllSeries()),
      child: const _SeriesPageContent(),
    );
  }
}

class _SeriesPageContent extends StatefulWidget {
  const _SeriesPageContent();

  @override
  State<_SeriesPageContent> createState() => _SeriesPageContentState();
}

class _SeriesPageContentState extends State<_SeriesPageContent> {
  final _searchController = TextEditingController();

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
        title: const Text(
          'Series',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppTheme.pureWhite),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: AppTheme.pureWhite),
              decoration: InputDecoration(
                hintText: 'Search series...',
                hintStyle: TextStyle(color: AppTheme.pureWhite.withOpacity(0.5)),
                prefixIcon: const Icon(Icons.search, color: AppTheme.accentBlue),
                filled: true,
                fillColor: AppTheme.charcoal,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (query) {
                if (query.isEmpty) {
                  context.read<SeriesBloc>().add(LoadAllSeries());
                } else {
                  context.read<SeriesBloc>().add(SearchSeries(query));
                }
              },
            ),
          ),

          // Series list
          Expanded(
            child: BlocConsumer<SeriesBloc, SeriesState>(
              listener: (context, state) {
                if (state is SeriesError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                } else if (state is SeriesOperationSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is SeriesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppTheme.accentBlue),
                  );
                } else if (state is SeriesLoaded) {
                  if (state.seriesList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.collections_bookmark,
                            size: 80,
                            color: AppTheme.pureWhite.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No series yet',
                            style: TextStyle(
                              color: AppTheme.pureWhite.withOpacity(0.5),
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Create your first series to track book collections',
                            style: TextStyle(
                              color: AppTheme.pureWhite.withOpacity(0.3),
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.seriesList.length,
                    itemBuilder: (context, index) {
                      final series = state.seriesList[index];
                      return SeriesCard(
                        series: series,
                        onTap: () {
                          context.push('/series/details', extra: series);
                        },
                        onEdit: () {
                          context.push('/series/create', extra: series);
                        },
                        onDelete: () {
                          _showDeleteConfirmation(context, series.id);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/series/create');
        },
        backgroundColor: AppTheme.accentBlue,
        child: const Icon(Icons.add, color: AppTheme.deepCharcoal),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String seriesId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text(
          'Delete Series',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        content: const Text(
          'Are you sure you want to delete this series? This will not delete the books.',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.pureWhite)),
          ),
          TextButton(
            onPressed: () {
              context.read<SeriesBloc>().add(DeleteSeries(seriesId));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}

