import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/recommendations_bloc.dart';
import '../bloc/recommendations_event.dart';
import '../bloc/recommendations_state.dart';
import '../widgets/recommendation_card.dart';

class RecommendationsPage extends StatelessWidget {
  const RecommendationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RecommendationsBloc>()..add(const LoadRecommendations()),
      child: Scaffold(
        backgroundColor: AppTheme.deepCharcoal,
        appBar: AppBar(
          backgroundColor: AppTheme.charcoal,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppTheme.accentPurple, size: 24),
              SizedBox(width: 12),
              Text(
                'Recommendations',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        body: BlocBuilder<RecommendationsBloc, RecommendationsState>(
          builder: (context, state) {
            if (state is RecommendationsLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentPurple),
                ),
              );
            } else if (state is RecommendationsLoaded) {
              if (state.recommendations.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 64,
                        color: AppTheme.pureWhite.withOpacity(0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No recommendations yet',
                        style: TextStyle(
                          color: AppTheme.pureWhite.withOpacity(0.7),
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add and rate some books to get personalized recommendations',
                        style: TextStyle(
                          color: AppTheme.pureWhite.withOpacity(0.5),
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
                itemCount: state.recommendations.length,
                itemBuilder: (context, index) {
                  final recommendation = state.recommendations[index];
                  return RecommendationCard(
                    recommendation: recommendation,
                    onTap: () {
                      context.push(
                        AppRouter.mediaDetails.replaceAll(':id', recommendation.item.id),
                      );
                    },
                  );
                },
              );
            } else if (state is RecommendationsError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppTheme.errorColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(
                        color: AppTheme.errorColor,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

