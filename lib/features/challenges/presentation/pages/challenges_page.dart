import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/di/injection.dart';
import '../bloc/challenges_bloc.dart';
import '../bloc/challenges_event.dart';
import '../bloc/challenges_state.dart';
import '../widgets/challenge_card.dart';
import '../widgets/create_challenge_dialog.dart';

class ChallengesPage extends StatelessWidget {
  const ChallengesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ChallengesBloc>()..add(const LoadChallengesEvent()),
      child: const _ChallengesView(),
    );
  }
}

class _ChallengesView extends StatelessWidget {
  const _ChallengesView();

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
          'Reading Challenges',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.accentBlue),
            onPressed: () => _showCreateChallengeDialog(context),
          ),
        ],
      ),
      body: BlocConsumer<ChallengesBloc, ChallengesState>(
        listener: (context, state) {
          if (state is ChallengesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          } else if (state is ChallengeCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Challenge created successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          } else if (state is ChallengeDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Challenge deleted'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ChallengesLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentBlue),
            );
          }

          if (state is ChallengesLoaded) {
            if (state.challenges.isEmpty) {
              return _buildEmptyState(context);
            }

            final activeChallenges = state.challenges
                .where((c) => c.isActive)
                .toList();
            final completedChallenges = state.challenges
                .where((c) => c.isCompleted)
                .toList();
            final upcomingChallenges = state.challenges
                .where((c) => !c.isActive && !c.isCompleted && DateTime.now().isBefore(c.startDate))
                .toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (activeChallenges.isNotEmpty) ...[
                    _buildSectionTitle('Active Challenges'),
                    const SizedBox(height: 12),
                    ...activeChallenges.map((challenge) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ChallengeCard(challenge: challenge),
                        )),
                    const SizedBox(height: 24),
                  ],
                  if (upcomingChallenges.isNotEmpty) ...[
                    _buildSectionTitle('Upcoming Challenges'),
                    const SizedBox(height: 12),
                    ...upcomingChallenges.map((challenge) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ChallengeCard(challenge: challenge),
                        )),
                    const SizedBox(height: 24),
                  ],
                  if (completedChallenges.isNotEmpty) ...[
                    _buildSectionTitle('Completed Challenges'),
                    const SizedBox(height: 12),
                    ...completedChallenges.map((challenge) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ChallengeCard(challenge: challenge),
                        )),
                  ],
                ],
              ),
            );
          }

          return _buildEmptyState(context);
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.pureWhite,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.emoji_events_outlined,
            size: 80,
            color: AppTheme.darkGray,
          ),
          const SizedBox(height: 16),
          const Text(
            'No challenges yet',
            style: TextStyle(
              color: AppTheme.lightGray,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Create your first reading challenge!',
            style: TextStyle(
              color: AppTheme.darkGray,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateChallengeDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create Challenge'),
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

  void _showCreateChallengeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<ChallengesBloc>(),
        child: const CreateChallengeDialog(),
      ),
    );
  }
}

