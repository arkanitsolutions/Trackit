import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../library/domain/repositories/i_media_repository.dart';
import '../../../library/domain/entities/media_item.dart';
import '../../../library/domain/entities/book.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> with SingleTickerProviderStateMixin {
  final _repository = getIt<IMediaRepository>();
  bool _isLoading = true;
  List<MediaItem> _allItems = [];
  List<Book> _books = [];

  late TabController _tabController;

  // Statistics
  int _totalBooks = 0;
  int _totalMovies = 0;
  int _totalAudiobooks = 0;
  int _completedItems = 0;
  int _inProgressItems = 0;
  int _plannedItems = 0;
  double _averageRating = 0.0;
  int _totalPagesRead = 0;
  int _booksThisMonth = 0;
  int _booksThisYear = 0;
  double _averageReadingPace = 0.0; // pages per day
  double _readingSpeed = 0.0; // pages per hour
  Map<String, int> _genreDistribution = {};
  Map<int, int> _booksPerMonth = {}; // month index -> count
  double _completionRate = 0.0;
  int _currentStreak = 0;
  int _longestStreak = 0;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);

    final result = await _repository.getAllItems();

    result.fold(
      (failure) {
        // Handle error
        setState(() => _isLoading = false);
      },
      (items) {
        _allItems = items;
        _books = items.whereType<Book>().toList();

        // Calculate basic statistics
        _totalBooks = items.where((item) => item.type == 'book').length;
        _totalMovies = items.where((item) => item.type == 'movie').length;
        _totalAudiobooks = items.where((item) => item.type == 'audiobook').length;

        _completedItems = items.where((item) => item.status == 'done' || item.status == 'Completed').length;
        _inProgressItems = items.where((item) => item.status == 'in_progress' || item.status == 'In Progress').length;
        _plannedItems = items.where((item) => item.status == 'todo' || item.status == 'To Watch' || item.status == 'To Read' || item.status == 'To Listen').length;

        final ratedItems = items.where((item) => item.rating != null && item.rating! > 0);
        if (ratedItems.isNotEmpty) {
          _averageRating = ratedItems.map((item) => item.rating!).reduce((a, b) => a + b) / ratedItems.length;
        }

        // Calculate completion rate
        final totalItems = items.length;
        _completionRate = totalItems > 0 ? (_completedItems / totalItems) * 100 : 0.0;

        // Calculate streaks
        _calculateStreaks(items);

        // Calculate book-specific statistics
        _calculateBookStatistics();

        setState(() => _isLoading = false);
      },
    );
  }

  void _calculateStreaks(List<MediaItem> items) {
    // Get all completion dates
    final completedItems = items
        .where((item) => item.status == 'done' || item.status == 'Completed')
        .toList();

    if (completedItems.isEmpty) {
      _currentStreak = 0;
      _longestStreak = 0;
      return;
    }

    // Sort by date
    completedItems.sort((a, b) => a.addedDate.compareTo(b.addedDate));

    int currentStreak = 1;
    int longestStreak = 1;
    DateTime? lastDate;

    for (final item in completedItems) {
      if (lastDate != null) {
        final daysDiff = item.addedDate.difference(lastDate).inDays;
        if (daysDiff <= 7) {
          // Within a week, continue streak
          currentStreak++;
          if (currentStreak > longestStreak) {
            longestStreak = currentStreak;
          }
        } else {
          currentStreak = 1;
        }
      }
      lastDate = item.addedDate;
    }

    _currentStreak = currentStreak;
    _longestStreak = longestStreak;
  }

  void _calculateBookStatistics() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final currentYear = DateTime(now.year);

    // Total pages read from completed books
    _totalPagesRead = _books
        .where((book) => book.status == 'done' || book.status == 'Completed')
        .where((book) => book.pageCount != null)
        .fold(0, (sum, book) => sum + book.pageCount!);

    // Books completed this month
    _booksThisMonth = _books
        .where((book) => book.status == 'done' || book.status == 'Completed')
        .where((book) => book.addedDate.isAfter(currentMonth))
        .length;

    // Books completed this year
    _booksThisYear = _books
        .where((book) => book.status == 'done' || book.status == 'Completed')
        .where((book) => book.addedDate.isAfter(currentYear))
        .length;

    // Calculate books per month for the last 12 months
    _booksPerMonth = {};
    for (int i = 0; i < 12; i++) {
      final month = DateTime(now.year, now.month - i);
      final nextMonth = DateTime(now.year, now.month - i + 1);

      final count = _books
          .where((book) => book.status == 'done' || book.status == 'Completed')
          .where((book) => book.addedDate.isAfter(month) && book.addedDate.isBefore(nextMonth))
          .length;

      _booksPerMonth[i] = count;
    }

    // Genre distribution from categories
    _genreDistribution = {};
    for (final book in _books) {
      for (final category in book.categories) {
        _genreDistribution[category] = (_genreDistribution[category] ?? 0) + 1;
      }
    }

    // Calculate average reading pace (pages per day)
    final completedBooks = _books.where((book) => book.status == 'done' || book.status == 'Completed').toList();
    if (completedBooks.isNotEmpty) {
      int totalDays = 0;
      int totalPages = 0;

      for (final book in completedBooks) {
        if (book.pageCount != null) {
          // Estimate reading time as days since added (simplified)
          final daysSinceAdded = DateTime.now().difference(book.addedDate).inDays;
          if (daysSinceAdded > 0) {
            totalDays += daysSinceAdded;
            totalPages += book.pageCount!;
          }
        }
      }

      if (totalDays > 0) {
        _averageReadingPace = totalPages / totalDays;
        // Estimate reading speed (assuming 8 hours reading per day)
        _readingSpeed = _averageReadingPace * 8;
      }
    }
  }
  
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
          'Statistics',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accentBlue,
          labelColor: AppTheme.pureWhite,
          unselectedLabelColor: AppTheme.lightGray,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Books'),
            Tab(text: 'Trends'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentBlue))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildBooksTab(),
                _buildTrendsTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.yearInReview),
        backgroundColor: AppTheme.accentBlue,
        icon: const Icon(Icons.auto_awesome, color: AppTheme.pureWhite),
        label: const Text(
          'Year in Review',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOverviewCards(),
          const SizedBox(height: 24),
          _buildSectionTitle('Media Type Distribution'),
          const SizedBox(height: 16),
          _buildMediaTypePieChart(),
          const SizedBox(height: 32),
          _buildSectionTitle('Status Breakdown'),
          const SizedBox(height: 16),
          _buildStatusBarChart(),
          const SizedBox(height: 32),
          _buildSectionTitle('Rating Distribution'),
          const SizedBox(height: 16),
          _buildRatingChart(),
        ],
      ),
    );
  }

  Widget _buildBooksTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBookStatsCards(),
          const SizedBox(height: 24),
          _buildSectionTitle('Genre Distribution'),
          const SizedBox(height: 16),
          _buildGenreChart(),
          const SizedBox(height: 32),
          _buildSectionTitle('Reading Pace'),
          const SizedBox(height: 16),
          _buildReadingPaceCard(),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Books Read Per Month'),
          const SizedBox(height: 16),
          _buildBooksPerMonthChart(),
          const SizedBox(height: 32),
          _buildSectionTitle('Pages Read Over Time'),
          const SizedBox(height: 16),
          _buildPagesOverTimeChart(),
        ],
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
  
  Widget _buildOverviewCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Items',
                '${_allItems.length}',
                Icons.library_books,
                AppTheme.accentBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Completed',
                '$_completedItems',
                Icons.check_circle,
                AppTheme.successColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'In Progress',
                '$_inProgressItems',
                Icons.play_circle,
                AppTheme.accentPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Avg Rating',
                _averageRating.toStringAsFixed(1),
                Icons.star,
                AppTheme.accentGold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Completion Rate',
                '${_completionRate.toStringAsFixed(1)}%',
                Icons.trending_up,
                AppTheme.accentBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Current Streak',
                '$_currentStreak',
                Icons.local_fire_department,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.lightGray,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMediaTypePieChart() {
    if (_allItems.isEmpty) {
      return _buildEmptyState('No data available');
    }
    
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: _totalBooks.toDouble(),
                    title: '$_totalBooks',
                    color: AppTheme.accentBlue,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureWhite,
                    ),
                  ),
                  PieChartSectionData(
                    value: _totalMovies.toDouble(),
                    title: '$_totalMovies',
                    color: AppTheme.accentPurple,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureWhite,
                    ),
                  ),
                  PieChartSectionData(
                    value: _totalAudiobooks.toDouble(),
                    title: '$_totalAudiobooks',
                    color: AppTheme.accentTeal,
                    radius: 60,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem('Books', _totalBooks, AppTheme.accentBlue),
                const SizedBox(height: 12),
                _buildLegendItem('Movies', _totalMovies, AppTheme.accentPurple),
                const SizedBox(height: 12),
                _buildLegendItem('Audiobooks', _totalAudiobooks, AppTheme.accentTeal),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLegendItem(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
            ),
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBarChart() {
    if (_allItems.isEmpty) {
      return _buildEmptyState('No data available');
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (_allItems.length * 1.2),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const titles = ['Planned', 'In Progress', 'Completed'];
                  if (value.toInt() >= 0 && value.toInt() < titles.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        titles[value.toInt()],
                        style: const TextStyle(
                          color: AppTheme.lightGray,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.darkGray.withOpacity(0.3),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [
                BarChartRodData(
                  toY: _plannedItems.toDouble(),
                  color: AppTheme.accentBlue,
                  width: 40,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [
                BarChartRodData(
                  toY: _inProgressItems.toDouble(),
                  color: AppTheme.accentPurple,
                  width: 40,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [
                BarChartRodData(
                  toY: _completedItems.toDouble(),
                  color: AppTheme.successColor,
                  width: 40,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingChart() {
    if (_allItems.isEmpty) {
      return _buildEmptyState('No data available');
    }

    // Count items by rating
    final ratingCounts = <int, int>{};
    for (int i = 1; i <= 5; i++) {
      ratingCounts[i] = 0;
    }

    for (final item in _allItems) {
      if (item.rating != null && item.rating! > 0) {
        final rating = item.rating!.round();
        if (rating >= 1 && rating <= 5) {
          ratingCounts[rating] = (ratingCounts[rating] ?? 0) + 1;
        }
      }
    }

    final maxCount = ratingCounts.values.isEmpty ? 1 : ratingCounts.values.reduce((a, b) => a > b ? a : b);

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (maxCount * 1.2).toDouble(),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 1 && value.toInt() <= 5) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${value.toInt()}',
                            style: const TextStyle(
                              color: AppTheme.lightGray,
                              fontSize: 12,
                            ),
                          ),
                          const Icon(Icons.star, color: AppTheme.accentGold, size: 12),
                        ],
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.darkGray.withOpacity(0.3),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(5, (index) {
            final rating = index + 1;
            return BarChartGroupData(
              x: rating,
              barRods: [
                BarChartRodData(
                  toY: (ratingCounts[rating] ?? 0).toDouble(),
                  color: AppTheme.accentGold,
                  width: 30,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            color: AppTheme.lightGray,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBookStatsCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Pages',
                _totalPagesRead.toString(),
                Icons.menu_book,
                AppTheme.accentBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'This Month',
                '$_booksThisMonth',
                Icons.calendar_today,
                AppTheme.accentPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'This Year',
                '$_booksThisYear',
                Icons.calendar_month,
                AppTheme.accentTeal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Total Books',
                '$_totalBooks',
                Icons.library_books,
                AppTheme.accentGold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Reading Speed',
                '${_readingSpeed.toStringAsFixed(0)} p/h',
                Icons.speed,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Longest Streak',
                '$_longestStreak',
                Icons.whatshot,
                Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGenreChart() {
    if (_genreDistribution.isEmpty) {
      return _buildEmptyState('No genre data available');
    }

    // Get top 5 genres
    final sortedGenres = _genreDistribution.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topGenres = sortedGenres.take(5).toList();

    final colors = [
      AppTheme.accentBlue,
      AppTheme.accentPurple,
      AppTheme.accentTeal,
      AppTheme.accentGold,
      AppTheme.accentPink,
    ];

    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: topGenres.asMap().entries.map((entry) {
                  final index = entry.key;
                  final genre = entry.value;
                  return PieChartSectionData(
                    value: genre.value.toDouble(),
                    title: '${genre.value}',
                    color: colors[index % colors.length],
                    radius: 70,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureWhite,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: topGenres.asMap().entries.map((entry) {
              final index = entry.key;
              final genre = entry.value;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    genre.key,
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingPaceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.speed,
            color: AppTheme.accentBlue,
            size: 48,
          ),
          const SizedBox(height: 16),
          Text(
            '${_averageReadingPace.toStringAsFixed(1)} pages/day',
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Average Reading Pace',
            style: TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksPerMonthChart() {
    if (_booksPerMonth.isEmpty) {
      return _buildEmptyState('No data available');
    }

    final now = DateTime.now();
    final maxCount = _booksPerMonth.values.isEmpty ? 1 : _booksPerMonth.values.reduce((a, b) => a > b ? a : b);

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (maxCount * 1.2).toDouble(),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final monthIndex = value.toInt();
                  if (monthIndex >= 0 && monthIndex < 12) {
                    final month = DateTime(now.year, now.month - monthIndex);
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('MMM').format(month),
                        style: const TextStyle(
                          color: AppTheme.lightGray,
                          fontSize: 10,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.darkGray.withOpacity(0.3),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(12, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: (_booksPerMonth[index] ?? 0).toDouble(),
                  color: AppTheme.accentBlue,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).reversed.toList(),
        ),
      ),
    );
  }

  Widget _buildPagesOverTimeChart() {
    if (_books.isEmpty) {
      return _buildEmptyState('No data available');
    }

    // Calculate cumulative pages over time
    final completedBooks = _books
        .where((book) => book.status == 'done' || book.status == 'Completed')
        .where((book) => book.pageCount != null)
        .toList()
      ..sort((a, b) => a.addedDate.compareTo(b.addedDate));

    if (completedBooks.isEmpty) {
      return _buildEmptyState('No completed books with page counts');
    }

    final spots = <FlSpot>[];
    int cumulativePages = 0;

    for (int i = 0; i < completedBooks.length; i++) {
      cumulativePages += completedBooks[i].pageCount!;
      spots.add(FlSpot(i.toDouble(), cumulativePages.toDouble()));
    }

    final maxPages = cumulativePages.toDouble();

    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.darkGray.withOpacity(0.3),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < completedBooks.length) {
                    if (value.toInt() % (completedBooks.length ~/ 5 + 1) == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          DateFormat('MMM').format(completedBooks[value.toInt()].addedDate),
                          style: const TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 12,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (completedBooks.length - 1).toDouble(),
          minY: 0,
          maxY: maxPages * 1.1,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: AppTheme.accentBlue,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.accentBlue,
                    strokeWidth: 2,
                    strokeColor: AppTheme.pureWhite,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: AppTheme.accentBlue.withOpacity(0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
