import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/series.dart';

class SeriesCard extends StatelessWidget {
  final Series series;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SeriesCard({
    super.key,
    required this.series,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.charcoal,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and menu
              Row(
                children: [
                  Expanded(
                    child: Text(
                      series.name,
                      style: const TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (series.isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'COMPLETED',
                        style: TextStyle(
                          color: AppTheme.successColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppTheme.pureWhite),
                    color: AppTheme.deepCharcoal,
                    onSelected: (value) {
                      if (value == 'edit') {
                        onEdit();
                      } else if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: AppTheme.accentBlue, size: 20),
                            SizedBox(width: 8),
                            Text('Edit', style: TextStyle(color: AppTheme.pureWhite)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: AppTheme.errorColor, size: 20),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppTheme.pureWhite)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Author
              if (series.author != null) ...[
                const SizedBox(height: 4),
                Text(
                  'by ${series.author}',
                  style: TextStyle(
                    color: AppTheme.pureWhite.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
              ],

              // Description
              if (series.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  series.description!,
                  style: TextStyle(
                    color: AppTheme.pureWhite.withOpacity(0.6),
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 12),

              // Progress bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${series.booksRead} of ${series.totalBooks} books',
                        style: TextStyle(
                          color: AppTheme.pureWhite.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${series.progress.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: AppTheme.accentBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: series.totalBooks > 0 ? series.booksRead / series.totalBooks : 0,
                      backgroundColor: AppTheme.deepCharcoal,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentBlue),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

