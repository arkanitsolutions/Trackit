import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/reviews_bloc.dart';
import '../bloc/reviews_event.dart';
import '../bloc/reviews_state.dart';
import '../widgets/review_card.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ReviewsBloc>()..add(LoadAllReviewsEvent()),
      child: Scaffold(
        backgroundColor: AppTheme.deepCharcoal,
        appBar: AppBar(
          backgroundColor: AppTheme.charcoal,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'My Reviews',
            style: TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list, color: AppTheme.pureWhite),
              onSelected: (value) {
                final bloc = context.read<ReviewsBloc>();
                if (value == 'all') {
                  bloc.add(LoadAllReviewsEvent());
                } else if (value == '5star') {
                  bloc.add(const FilterReviewsByRatingEvent(5.0));
                } else if (value == '4star') {
                  bloc.add(const FilterReviewsByRatingEvent(4.0));
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'all', child: Text('All Reviews')),
                const PopupMenuItem(value: '5star', child: Text('5 Stars')),
                const PopupMenuItem(value: '4star', child: Text('4+ Stars')),
              ],
            ),
          ],
        ),
        body: BlocBuilder<ReviewsBloc, ReviewsState>(
          builder: (context, state) {
            if (state is ReviewsLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppTheme.accentBlue),
              );
            }

            if (state is ReviewsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(color: AppTheme.pureWhite),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            if (state is ReviewsLoaded) {
              if (state.reviews.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.rate_review_outlined, size: 64, color: AppTheme.slateGray),
                      SizedBox(height: 16),
                      Text(
                        'No reviews yet',
                        style: TextStyle(
                          color: AppTheme.slateGray,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Start reviewing your books, movies, and audiobooks!',
                        style: TextStyle(
                          color: AppTheme.slateGray,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.reviews.length,
                itemBuilder: (context, index) {
                  final review = state.reviews[index];
                  return ReviewCard(
                    review: review,
                    onTap: () {
                      // Navigate to media details
                      context.push('/media/${review.mediaId}');
                    },
                    onEdit: () {
                      context.push('/reviews/edit/${review.id}');
                    },
                    onDelete: () {
                      _showDeleteDialog(context, review.id);
                    },
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String reviewId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text(
          'Delete Review',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        content: const Text(
          'Are you sure you want to delete this review?',
          style: TextStyle(color: AppTheme.lightSlate),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.lightSlate)),
          ),
          TextButton(
            onPressed: () {
              final bloc = context.read<ReviewsBloc>();
              bloc.add(DeleteReviewEvent(reviewId));
              Navigator.pop(dialogContext);
              // Reload reviews after deletion
              Future.delayed(const Duration(milliseconds: 500), () {
                bloc.add(LoadAllReviewsEvent());
              });
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}

