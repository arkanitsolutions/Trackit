import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/reading_challenge.dart';
import '../bloc/challenges_bloc.dart';
import '../bloc/challenges_event.dart';

class ChallengeCard extends StatelessWidget {
  final ReadingChallenge challenge;

  const ChallengeCard({
    super.key,
    required this.challenge,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercentage = challenge.progressPercentage;
    final isCompleted = challenge.isCompleted;
    final isActive = challenge.isActive;

    Color statusColor;
    if (isCompleted) {
      statusColor = AppTheme.successColor;
    } else if (isActive) {
      statusColor = AppTheme.accentBlue;
    } else {
      statusColor = AppTheme.darkGray;
    }

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
        border: Border.all(
          color: statusColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          onTap: () => _showChallengeDetails(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            challenge.title,
                            style: const TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            challenge.description,
                            style: const TextStyle(
                              color: AppTheme.lightGray,
                              fontSize: 14,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildStatusBadge(isCompleted, isActive),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${challenge.currentCount} / ${challenge.targetCount} books',
                            style: const TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progressPercentage / 100,
                              backgroundColor: AppTheme.darkGray,
                              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      '${progressPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppTheme.lightGray,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${DateFormat('MMM d, y').format(challenge.startDate)} - ${DateFormat('MMM d, y').format(challenge.endDate)}',
                      style: const TextStyle(
                        color: AppTheme.lightGray,
                        fontSize: 12,
                      ),
                    ),
                    if (isActive) ...[
                      const Spacer(),
                      Text(
                        '${challenge.daysRemaining} days left',
                        style: const TextStyle(
                          color: AppTheme.accentBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isCompleted, bool isActive) {
    String label;
    Color color;
    IconData icon;

    if (isCompleted) {
      label = 'Completed';
      color = AppTheme.successColor;
      icon = Icons.check_circle;
    } else if (isActive) {
      label = 'Active';
      color = AppTheme.accentBlue;
      icon = Icons.play_circle;
    } else {
      label = 'Upcoming';
      color = AppTheme.darkGray;
      icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showChallengeDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.richBlack,
        title: Text(
          challenge.title,
          style: const TextStyle(color: AppTheme.pureWhite),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              challenge.description,
              style: const TextStyle(color: AppTheme.lightGray),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Target', '${challenge.targetCount} books'),
            _buildDetailRow('Progress', '${challenge.currentCount} books (${challenge.progressPercentage.toStringAsFixed(0)}%)'),
            _buildDetailRow('Remaining', '${challenge.remainingBooks} books'),
            _buildDetailRow('Start Date', DateFormat('MMM d, y').format(challenge.startDate)),
            _buildDetailRow('End Date', DateFormat('MMM d, y').format(challenge.endDate)),
            if (challenge.isActive)
              _buildDetailRow('Days Left', '${challenge.daysRemaining} days'),
            if (challenge.isCompleted && challenge.completedDate != null)
              _buildDetailRow('Completed On', DateFormat('MMM d, y').format(challenge.completedDate!)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<ChallengesBloc>().add(DeleteChallengeEvent(challenge.id));
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: AppTheme.accentBlue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

