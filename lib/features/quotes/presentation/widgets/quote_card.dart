import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/quote.dart';

class QuoteCard extends StatelessWidget {
  final Quote quote;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;
  final VoidCallback onEdit;

  const QuoteCard({
    super.key,
    required this.quote,
    required this.onDelete,
    required this.onToggleFavorite,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.charcoal,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: quote.color != null
            ? BorderSide(color: _getColorFromName(quote.color!), width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with book title and actions
              Row(
                children: [
                  Expanded(
                    child: Text(
                      quote.mediaTitle,
                      style: const TextStyle(
                        color: AppTheme.accentBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      quote.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: quote.isFavorite ? AppTheme.accentPink : AppTheme.slateGray,
                      size: 20,
                    ),
                    onPressed: onToggleFavorite,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, color: AppTheme.slateGray, size: 20),
                    color: AppTheme.darkGray,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        onTap: onEdit,
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 20, color: AppTheme.accentBlue),
                            SizedBox(width: 8),
                            Text('Edit', style: TextStyle(color: AppTheme.pureWhite)),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        onTap: onDelete,
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: AppTheme.errorColor),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Quote text with quotation marks
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.format_quote, color: AppTheme.slateGray, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      quote.text,
                      style: const TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),

              // Note if available
              if (quote.note != null && quote.note!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkGray,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.note, color: AppTheme.accentTeal, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          quote.note!,
                          style: const TextStyle(
                            color: AppTheme.paleGray,
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Page/Chapter info
              if (quote.pageNumber != null || quote.chapter != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      if (quote.pageNumber != null) ...[
                        const Icon(Icons.bookmark, color: AppTheme.slateGray, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Page ${quote.pageNumber}',
                          style: const TextStyle(
                            color: AppTheme.slateGray,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (quote.pageNumber != null && quote.chapter != null)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('•', style: TextStyle(color: AppTheme.slateGray)),
                        ),
                      if (quote.chapter != null)
                        Text(
                          quote.chapter!,
                          style: const TextStyle(
                            color: AppTheme.slateGray,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),

              // Tags
              if (quote.tags.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quote.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.accentPurple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: AppTheme.accentPurple,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),

              // Date
              const SizedBox(height: 8),
              Text(
                'Added ${DateFormat('MMM d, yyyy').format(quote.createdAt)}',
                style: const TextStyle(
                  color: AppTheme.slateGray,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorFromName(String name) {
    switch (name) {
      case 'yellow':
        return Colors.yellow.shade700;
      case 'green':
        return Colors.green.shade400;
      case 'blue':
        return Colors.blue.shade400;
      case 'pink':
        return Colors.pink.shade300;
      case 'orange':
        return Colors.orange.shade400;
      case 'purple':
        return Colors.purple.shade300;
      default:
        return Colors.yellow.shade700;
    }
  }
}

