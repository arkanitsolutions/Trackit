import 'package:flutter/material.dart';
import '../../domain/entities/year_in_review.dart';

class YearInReviewCard extends StatelessWidget {
  final YearInReview yearInReview;

  const YearInReviewCard({super.key, required this.yearInReview});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.7),
            ],
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${yearInReview.year} Year in Review',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your journey through ${yearInReview.totalItemsConsumed} items',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 24),
            _buildHighlight(
              icon: Icons.book,
              label: 'Books Read',
              value: yearInReview.totalBooks.toString(),
            ),
            const SizedBox(height: 12),
            _buildHighlight(
              icon: Icons.movie,
              label: 'Movies Watched',
              value: yearInReview.totalMovies.toString(),
            ),
            const SizedBox(height: 12),
            _buildHighlight(
              icon: Icons.headphones,
              label: 'Audiobooks Listened',
              value: yearInReview.totalAudiobooks.toString(),
            ),
            const SizedBox(height: 12),
            _buildHighlight(
              icon: Icons.videogame_asset,
              label: 'Games Played',
              value: yearInReview.totalVideoGames.toString(),
            ),
            const SizedBox(height: 24),
            if (yearInReview.totalPagesRead > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '📖 Total Pages Read',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      yearInReview.totalPagesRead.toString(),
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlight({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

