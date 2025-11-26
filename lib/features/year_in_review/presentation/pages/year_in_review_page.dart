import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection.dart';
import '../bloc/year_in_review_bloc.dart';
import '../bloc/year_in_review_event.dart';
import '../bloc/year_in_review_state.dart';
import '../widgets/year_in_review_card.dart';
import '../widgets/stats_card.dart';

class YearInReviewPage extends StatefulWidget {
  final int? year;

  const YearInReviewPage({super.key, this.year});

  @override
  State<YearInReviewPage> createState() => _YearInReviewPageState();
}

class _YearInReviewPageState extends State<YearInReviewPage> {
  late final YearInReviewBloc _bloc;
  final ScreenshotController _screenshotController = ScreenshotController();
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<YearInReviewBloc>();
    _selectedYear = widget.year ?? DateTime.now().year;
    _bloc.add(LoadYearInReviewEvent(_selectedYear));
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  Future<void> _shareYearInReview() async {
    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        // Save to temporary file and share
        await Share.shareXFiles(
          [XFile.fromData(image, mimeType: 'image/png', name: 'year_in_review_$_selectedYear.png')],
          text: 'My $_selectedYear Year in Review! 📚🎬🎮',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$_selectedYear Year in Review'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _bloc.add(RefreshYearInReviewEvent(_selectedYear)),
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareYearInReview,
            tooltip: 'Share',
          ),
        ],
      ),
      body: BlocBuilder<YearInReviewBloc, YearInReviewState>(
        bloc: _bloc,
        builder: (context, state) {
          if (state is YearInReviewLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generating your year in review...'),
                ],
              ),
            );
          }

          if (state is YearInReviewError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _bloc.add(LoadYearInReviewEvent(_selectedYear)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is YearInReviewLoaded) {
            final yearInReview = state.yearInReview;

            return Screenshot(
              controller: _screenshotController,
              child: Container(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Year selector
                    if (state.availableYears.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Text('Year: ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButton<int>(
                                  value: _selectedYear,
                                  isExpanded: true,
                                  items: state.availableYears.map((year) {
                                    return DropdownMenuItem(
                                      value: year,
                                      child: Text(year.toString()),
                                    );
                                  }).toList(),
                                  onChanged: (year) {
                                    if (year != null) {
                                      setState(() => _selectedYear = year);
                                      _bloc.add(LoadYearInReviewEvent(year));
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Main summary card
                    YearInReviewCard(yearInReview: yearInReview),
                    const SizedBox(height: 16),

                    // Overall statistics
                    StatsCard(
                      title: 'Overall Statistics',
                      stats: {
                        'Total Items': yearInReview.totalItemsConsumed.toString(),
                        'Books': yearInReview.totalBooks.toString(),
                        'Movies': yearInReview.totalMovies.toString(),
                        'TV Series': yearInReview.totalTvSeries.toString(),
                        'Video Games': yearInReview.totalVideoGames.toString(),
                        'Audiobooks': yearInReview.totalAudiobooks.toString(),
                      },
                    ),
                    const SizedBox(height: 16),

                    // Books statistics
                    if (yearInReview.totalBooks > 0) ...[
                      StatsCard(
                        title: 'Books',
                        stats: {
                          'Total Pages Read': yearInReview.totalPagesRead.toString(),
                          'Average Book Length': '${yearInReview.averageBookLength} pages',
                          if (yearInReview.favoriteAuthor != null)
                            'Favorite Author': '${yearInReview.favoriteAuthor} (${yearInReview.favoriteAuthorCount} books)',
                          if (yearInReview.longestBook != null)
                            'Longest Book': '${yearInReview.longestBook} (${yearInReview.longestBookPages} pages)',
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Movies statistics
                    if (yearInReview.totalMovies > 0) ...[
                      StatsCard(
                        title: 'Movies',
                        stats: {
                          'Total Minutes': yearInReview.totalMovieMinutes.toString(),
                          'Total Hours': '${(yearInReview.totalMovieMinutes / 60).toStringAsFixed(1)} hours',
                          if (yearInReview.favoriteDirector != null)
                            'Favorite Director': '${yearInReview.favoriteDirector} (${yearInReview.favoriteDirectorCount} movies)',
                          if (yearInReview.longestMovieTitle != null)
                            'Longest Movie': '${yearInReview.longestMovieTitle} (${yearInReview.longestMovieMinutes} min)',
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Audiobooks statistics
                    if (yearInReview.totalAudiobooks > 0) ...[
                      StatsCard(
                        title: 'Audiobooks',
                        stats: {
                          'Total Hours': '${yearInReview.totalAudiobookHours.toStringAsFixed(1)} hours',
                          if (yearInReview.favoriteNarrator != null)
                            'Favorite Narrator': '${yearInReview.favoriteNarrator} (${yearInReview.favoriteNarratorCount} audiobooks)',
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Ratings & Reviews
                    StatsCard(
                      title: 'Ratings & Reviews',
                      stats: {
                        'Average Rating': yearInReview.averageRating.toStringAsFixed(1),
                        'Items Rated': yearInReview.totalRatings.toString(),
                        if (yearInReview.highestRatedItem != null)
                          'Highest Rated': '${yearInReview.highestRatedItem} (${yearInReview.highestRating?.toStringAsFixed(1)}⭐)',
                      },
                    ),
                    const SizedBox(height: 16),

                    // Streaks & Engagement
                    StatsCard(
                      title: 'Streaks & Engagement',
                      stats: {
                        'Current Streak': '${yearInReview.currentStreak} days',
                        'Longest Streak': '${yearInReview.longestStreak} days',
                        'Total Reading Days': yearInReview.totalReadingDays.toString(),
                        'Unique Creators': yearInReview.totalUniqueCreators.toString(),
                      },
                    ),
                    const SizedBox(height: 16),

                    // Insights
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '💡 Insights',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Text('• Your favorite media type was ${yearInReview.mostConsumedMediaType}'),
                            if (yearInReview.totalHoursSpent > 0)
                              Text('• You spent ${yearInReview.totalHoursSpent.toStringAsFixed(0)} hours consuming media'),
                            if (yearInReview.wasProductiveYear)
                              const Text('• This was a productive year! 🎉'),
                            Text('• Completion rate: ${(yearInReview.completionRate * 100).toStringAsFixed(1)}%'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('No data available'));
        },
      ),
    );
  }
}

