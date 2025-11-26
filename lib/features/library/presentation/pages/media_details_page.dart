import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/audiobook.dart';
import '../bloc/media_details_bloc.dart';
import '../bloc/media_details_event.dart';
import '../bloc/media_details_state.dart';
import '../widgets/download_progress_widget.dart';
import '../widgets/set_progress_dialog.dart';
import '../../../lists/presentation/widgets/add_to_list_dialog.dart';

class MediaDetailsPage extends StatelessWidget {
  final String mediaId;

  const MediaDetailsPage({super.key, required this.mediaId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MediaDetailsBloc>()
        ..add(LoadMediaDetailsEvent(mediaId)),
      child: const MediaDetailsView(),
    );
  }
}

class MediaDetailsView extends StatelessWidget {
  const MediaDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      body: BlocBuilder<MediaDetailsBloc, MediaDetailsState>(
        builder: (context, state) {
          if (state is MediaDetailsLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.accentBlue,
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Loading details...',
                    style: TextStyle(
                      color: AppTheme.textSecondaryColor,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          } else if (state is MediaDetailsLoaded) {
            return _buildDetails(context, state);
          } else if (state is MediaDetailsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.errorColor.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        size: 64,
                        color: AppTheme.errorColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Error Loading Details',
                      style: TextStyle(
                        color: AppTheme.textPrimaryColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      style: const TextStyle(
                        color: AppTheme.textSecondaryColor,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                      label: const Text('Go Back'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentBlue,
                        foregroundColor: AppTheme.pureWhite,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildDetails(BuildContext context, MediaDetailsLoaded state) {
    final item = state.item;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 350,
          pinned: true,
          backgroundColor: AppTheme.richBlack,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.pureBlack.withOpacity(0.6),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.slateGray.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.pureWhite,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Cover Image
                item.coverUrl != null
                    ? _buildCoverImage(item.coverUrl!)
                    : Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.mediumGray,
                              AppTheme.darkGray,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.image_not_supported_rounded,
                          size: 80,
                          color: AppTheme.textTertiaryColor,
                        ),
                      ),
                // Gradient Overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppTheme.pureBlack.withOpacity(0.7),
                        AppTheme.deepCharcoal,
                      ],
                      stops: const [0.0, 0.7, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                _buildMetadata(context, item),
                const SizedBox(height: 16),
                _buildStatusChips(context, item.status),
                const SizedBox(height: 16),
                if (item.description != null) ...[
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.description!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                ],
                _buildTypeSpecificInfo(context, item),
                const SizedBox(height: 24),
                // Download progress widget
                if (state.isDownloading || state.downloadError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DownloadProgressWidget(
                      progress: state.downloadProgress ?? 0.0,
                      isDownloading: state.isDownloading,
                      errorMessage: state.downloadError,
                      onCancel: () {
                        context.read<MediaDetailsBloc>().add(const CancelDownloadEvent());
                      },
                    ),
                  ),
                _buildActionButtons(context, state),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadata(BuildContext context, item) {
    final metadata = <String>[];

    if (item is Book && item.author != null) {
      metadata.add('By ${item.author}');
    } else if (item is Movie && item.releaseYear != null) {
      metadata.add('${item.releaseYear}');
    } else if (item is AudioBook && item.author != null) {
      metadata.add('By ${item.author}');
    }

    if (item is Movie && item.runtime != null) {
      metadata.add('${item.runtime} min');
    }

    return Text(
      metadata.join(' • '),
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondaryColor,
          ),
    );
  }

  Widget _buildStatusChips(BuildContext context, String currentStatus) {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('To Do'),
          selected: currentStatus == MediaStatus.todo,
          onSelected: (selected) {
            if (selected) {
              context
                  .read<MediaDetailsBloc>()
                  .add(const UpdateMediaStatusEvent(MediaStatus.todo));
            }
          },
        ),
        ChoiceChip(
          label: const Text('In Progress'),
          selected: currentStatus == MediaStatus.inProgress,
          onSelected: (selected) {
            if (selected) {
              context
                  .read<MediaDetailsBloc>()
                  .add(const UpdateMediaStatusEvent(MediaStatus.inProgress));
            }
          },
        ),
        ChoiceChip(
          label: const Text('Done'),
          selected: currentStatus == MediaStatus.done,
          onSelected: (selected) {
            if (selected) {
              context
                  .read<MediaDetailsBloc>()
                  .add(const UpdateMediaStatusEvent(MediaStatus.done));
            }
          },
        ),
      ],
    );
  }

  Widget _buildTypeSpecificInfo(BuildContext context, item) {
    if (item is Book) {
      return BlocBuilder<MediaDetailsBloc, MediaDetailsState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Reading Progress Section
              if (state is MediaDetailsLoaded && state.progress != null) ...[
                _buildProgressSection(context, item, state.progress!),
                const SizedBox(height: 16),
              ],
              if (item.pageCount != null)
                _buildInfoRow('Pages', '${item.pageCount}'),
              if (item.publisher != null)
                _buildInfoRow('Publisher', item.publisher!),
              if (item.isbn != null) _buildInfoRow('ISBN', item.isbn!),
              if (item.categories.isNotEmpty)
                _buildInfoRow('Categories', item.categories.join(', ')),
            ],
          );
        },
      );
    } else if (item is Movie) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.director != null)
            _buildInfoRow('Director', item.director!),
          if (item.genres.isNotEmpty)
            _buildInfoRow('Genres', item.genres.join(', ')),
          if (item.cast.isNotEmpty)
            _buildInfoRow('Cast', item.cast.join(', ')),
          if (item.tmdbRating != null)
            _buildInfoRow('TMDB Rating', '${item.tmdbRating}/10'),
        ],
      );
    } else if (item is AudioBook) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.narrator != null)
            _buildInfoRow('Narrator', item.narrator!),
          if (item.durationSeconds != null)
            _buildInfoRow(
              'Duration',
              '${(item.durationSeconds! / 3600).toStringAsFixed(1)} hours',
            ),
          if (item.publisher != null)
            _buildInfoRow('Publisher', item.publisher!),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, MediaDetailsLoaded state) {
    final item = state.item;

    if (item is Book) {
      final hasFile = item.filePath != null && item.filePath!.isNotEmpty;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Set Progress Button
          OutlinedButton.icon(
            onPressed: () async {
              final result = await showDialog<Map<String, dynamic>>(
                context: context,
                builder: (context) => SetProgressDialog(
                  book: item,
                  currentProgress: state.progress?.progressPercentage,
                  currentPosition: state.progress?.position,
                ),
              );

              if (result != null && context.mounted) {
                context.read<MediaDetailsBloc>().add(
                  UpdateReadingProgressEvent(
                    mediaId: item.id,
                    position: result['position'] as String,
                    progressPercentage: result['progressPercentage'] as double,
                  ),
                );
              }
            },
            icon: const Icon(Icons.auto_stories_rounded, size: 20),
            label: const Text('Set Reading Progress'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentBlue,
              side: const BorderSide(color: AppTheme.accentBlue),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          // Add to List Button
          OutlinedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AddToListDialog(
                  bookId: item.id,
                  bookTitle: item.title,
                ),
              );
            },
            icon: const Icon(Icons.playlist_add, size: 20),
            label: const Text('Add to List'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentTeal,
              side: const BorderSide(color: AppTheme.accentTeal),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 8),
          if (hasFile)
            ElevatedButton.icon(
              onPressed: () {
                context.push(AppRouter.reader, extra: item);
              },
              icon: const Icon(Icons.menu_book),
              label: const Text('Read'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: state.isDownloading ? null : () {
                // For demo purposes, we'll use a placeholder URL
                // In production, this would come from Google Books API or similar
                final fileName = '${item.title.replaceAll(' ', '_')}.epub';
                context.read<MediaDetailsBloc>().add(
                  DownloadEpubEvent(
                    url: 'https://example.com/books/${item.id}.epub',
                    fileName: fileName,
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Download EPUB'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.gray11,
                foregroundColor: AppTheme.gray2,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          if (hasFile) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                context.read<MediaDetailsBloc>().add(
                  DeleteDownloadedFileEvent(item.filePath!),
                );
              },
              icon: const Icon(Icons.delete_outline, size: 20),
              label: const Text('Delete Downloaded File'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red[400],
                side: BorderSide(color: Colors.red[400]!.withOpacity(0.5)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ],
      );
    } else if (item is AudioBook) {
      return ElevatedButton.icon(
        onPressed: () {
          context.push(AppRouter.player, extra: item);
        },
        icon: const Icon(Icons.play_arrow),
        label: const Text('Play'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildCoverImage(String coverUrl) {
    // Check if it's a local file path
    if (coverUrl.startsWith('/') || coverUrl.contains('\\') || coverUrl.startsWith('file://')) {
      final filePath = coverUrl.replaceFirst('file://', '');
      final file = File(filePath);

      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
        );
      }
    }

    // Otherwise, treat as network URL
    return CachedNetworkImage(
      imageUrl: coverUrl,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.mediumGray,
              AppTheme.darkGray,
            ],
          ),
        ),
        child: const Icon(
          Icons.broken_image_rounded,
          size: 80,
          color: AppTheme.textTertiaryColor,
        ),
      ),
    );
  }

  Widget _buildProgressSection(BuildContext context, Book book, progress) {
    final progressPercentage = (progress.progressPercentage * 100).clamp(0, 100);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.accentBlue.withOpacity(0.15),
            AppTheme.accentBlue.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.accentBlue.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppTheme.accentBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Reading Progress',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.progressPercentage,
              minHeight: 8,
              backgroundColor: AppTheme.darkGray,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentBlue),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (progress.position.isNotEmpty && progress.position.startsWith('page '))
                Text(
                  progress.position.replaceFirst('page ', 'Page '),
                  style: const TextStyle(
                    color: AppTheme.lightGray,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              Text(
                '${progressPercentage.toStringAsFixed(1)}% Complete',
                style: const TextStyle(
                  color: AppTheme.accentBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (progress.lastUpdated != null) ...[
            const SizedBox(height: 8),
            Text(
              'Last updated: ${_formatDate(progress.lastUpdated)}',
              style: const TextStyle(
                color: AppTheme.textTertiaryColor,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
      }
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

