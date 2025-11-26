import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../library/domain/entities/audiobook.dart';
import '../bloc/player_bloc.dart';
import '../bloc/player_event.dart';
import '../bloc/player_state.dart';

class EnhancedAudioPlayerPage extends StatelessWidget {
  final AudioBook audiobook;

  const EnhancedAudioPlayerPage({super.key, required this.audiobook});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PlayerBloc>()
        ..add(InitializePlayerEvent(
          audiobookId: audiobook.id,
          audioUrl: audiobook.filePath ?? audiobook.fileUrl ?? '',
        )),
      child: EnhancedAudioPlayerView(audiobook: audiobook),
    );
  }
}

class EnhancedAudioPlayerView extends StatefulWidget {
  final AudioBook audiobook;

  const EnhancedAudioPlayerView({super.key, required this.audiobook});

  @override
  State<EnhancedAudioPlayerView> createState() => _EnhancedAudioPlayerViewState();
}

class _EnhancedAudioPlayerViewState extends State<EnhancedAudioPlayerView> {
  double _playbackSpeed = 1.0;
  bool _showSpeedMenu = false;
  bool _showSleepTimerMenu = false;

  // For smooth seeking without lag
  bool _isSeeking = false;
  double? _seekPosition;

  final List<double> _speedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  final List<int> _sleepTimerOptions = [5, 10, 15, 30, 45, 60]; // minutes

  // Skip intervals
  int _skipBackwardSeconds = 10;
  int _skipForwardSeconds = 30;
  final List<int> _skipIntervalOptions = [5, 10, 15, 30, 60];

  // Bookmarks
  final List<Duration> _bookmarks = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: BlocBuilder<PlayerBloc, PlayerState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null) {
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
                    state.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return SafeArea(
            child: Column(
              children: [
                _buildAppBar(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildCoverArt(),
                        const SizedBox(height: 32),
                        _buildTitle(),
                        const SizedBox(height: 8),
                        _buildAuthor(),
                        const SizedBox(height: 24),
                        _buildMetadataInfo(state),
                        const SizedBox(height: 32),
                        _buildProgressBar(context, state),
                        const SizedBox(height: 24),
                        _buildTimeDisplay(state),
                        const SizedBox(height: 32),
                        _buildMainControls(context, state),
                        const SizedBox(height: 24),
                        _buildAdditionalControls(context, state),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return BlocBuilder<PlayerBloc, PlayerState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Expanded(
                child: Text(
                  'Now Playing',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.bookmark,
                  color: _bookmarks.isNotEmpty ? AppTheme.accentBlue : null,
                ),
                onPressed: () => _showBookmarks(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCoverArt() {
    return Hero(
      tag: 'audiobook_cover_${widget.audiobook.id}',
      child: Container(
        width: 300,
        height: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: widget.audiobook.coverUrl != null
              ? (widget.audiobook.coverUrl!.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: widget.audiobook.coverUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => _buildPlaceholderCover(),
                      errorWidget: (context, url, error) => _buildPlaceholderCover(),
                    )
                  : Image.file(
                      File(widget.audiobook.coverUrl!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholderCover(),
                    ))
              : _buildPlaceholderCover(),
        ),
      ),
    );
  }

  Widget _buildPlaceholderCover() {
    return Container(
      color: AppTheme.primaryColor.withOpacity(0.2),
      child: const Center(
        child: Icon(
          Icons.headphones,
          size: 100,
          color: AppTheme.primaryColor,
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      widget.audiobook.title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildAuthor() {
    final author = widget.audiobook.author ?? widget.audiobook.narrator ?? 'Unknown Author';
    return Text(
      author,
      style: const TextStyle(
        fontSize: 16,
        color: AppTheme.textSecondaryColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMetadataInfo(PlayerState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildInfoChip(
          icon: Icons.speed,
          label: '${_playbackSpeed}x',
          onTap: () => setState(() => _showSpeedMenu = !_showSpeedMenu),
        ),
        _buildInfoChip(
          icon: Icons.timer,
          label: 'Sleep',
          onTap: () => setState(() => _showSleepTimerMenu = !_showSleepTimerMenu),
        ),
        if (widget.audiobook.durationSeconds != null)
          _buildInfoChip(
            icon: Icons.access_time,
            label: _formatDuration(Duration(seconds: widget.audiobook.durationSeconds!)),
          ),
      ],
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, PlayerState state) {
    // Use seek position if currently seeking, otherwise use actual position
    final position = _isSeeking
        ? (_seekPosition ?? 0.0)
        : (state.position.inSeconds.toDouble());
    final duration = state.duration?.inSeconds.toDouble() ?? 1.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: AppTheme.primaryColor.withOpacity(0.2),
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withOpacity(0.2),
          ),
          child: Slider(
            value: position.clamp(0.0, duration),
            min: 0.0,
            max: duration,
            onChangeStart: (value) {
              // Start seeking - stop updating from stream
              setState(() {
                _isSeeking = true;
                _seekPosition = value;
              });
            },
            onChanged: (value) {
              // Update UI only, don't seek yet
              setState(() {
                _seekPosition = value;
              });
            },
            onChangeEnd: (value) {
              // Seek to final position
              context.read<PlayerBloc>().add(SeekEvent(Duration(seconds: value.toInt())));
              // Resume normal updates after a short delay
              Future.delayed(const Duration(milliseconds: 200), () {
                if (mounted) {
                  setState(() {
                    _isSeeking = false;
                    _seekPosition = null;
                  });
                }
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMainControls(BuildContext context, PlayerState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Chapter navigation (only show if multiple chapters)
        if (state.hasMultipleChapters) ...[
          _buildChapterInfo(context, state),
          const SizedBox(height: 16),
        ],
        // Main playback controls
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Previous chapter or skip backward
            if (state.hasMultipleChapters)
              IconButton(
                icon: const Icon(Icons.skip_previous),
                iconSize: 40,
                onPressed: state.currentChapterIndex > 0
                    ? () {
                        context.read<PlayerBloc>().add(const PreviousChapterEvent());
                      }
                    : null,
              )
            else
              GestureDetector(
                onLongPress: () => _showSkipIntervalPicker(context, isForward: false),
                child: IconButton(
                  icon: Icon(_skipBackwardSeconds == 10 ? Icons.replay_10 : Icons.replay_30),
                  iconSize: 40,
                  onPressed: () {
                    final currentPosition = state.position;
                    final newPosition = currentPosition - Duration(seconds: _skipBackwardSeconds);
                    context.read<PlayerBloc>().add(SeekEvent(newPosition));
                  },
                ),
              ),
            // Play/Pause button
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.primaryColor.withOpacity(0.7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  state.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                  color: Colors.white,
                ),
                onPressed: () {
                  if (state.isPlaying) {
                    context.read<PlayerBloc>().add(const PauseEvent());
                  } else {
                    context.read<PlayerBloc>().add(const PlayEvent());
                  }
                },
              ),
            ),
            // Next chapter or skip forward
            if (state.hasMultipleChapters)
              IconButton(
                icon: const Icon(Icons.skip_next),
                iconSize: 40,
                onPressed: state.currentChapterIndex < state.totalChapters - 1
                    ? () {
                        context.read<PlayerBloc>().add(const NextChapterEvent());
                      }
                    : null,
              )
            else
              GestureDetector(
                onLongPress: () => _showSkipIntervalPicker(context, isForward: true),
                child: IconButton(
                  icon: Icon(_skipForwardSeconds == 10 ? Icons.forward_10 : Icons.forward_30),
                  iconSize: 40,
                  onPressed: () {
                    final currentPosition = state.position;
                    final newPosition = currentPosition + Duration(seconds: _skipForwardSeconds);
                    context.read<PlayerBloc>().add(SeekEvent(newPosition));
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildChapterInfo(BuildContext context, PlayerState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.library_books,
            size: 18,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 8),
          Text(
            'Chapter ${state.currentChapterIndex + 1} of ${state.totalChapters}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalControls(BuildContext context, PlayerState state) {
    return Column(
      children: [
        if (_showSpeedMenu) _buildSpeedMenu(context),
        if (_showSleepTimerMenu) _buildSleepTimerMenu(context),
      ],
    );
  }

  Widget _buildSpeedMenu(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Playback Speed',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => setState(() => _showSpeedMenu = false),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _speedOptions.map((speed) {
              final isSelected = _playbackSpeed == speed;
              return GestureDetector(
                onTap: () {
                  setState(() => _playbackSpeed = speed);
                  context.read<PlayerBloc>().add(SetSpeedEvent(speed));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${speed}x',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.white : AppTheme.primaryColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTimerMenu(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sleep Timer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => setState(() => _showSleepTimerMenu = false),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _sleepTimerOptions.map((minutes) {
              return GestureDetector(
                onTap: () {
                  context.read<PlayerBloc>().add(SetSleepTimerEvent(minutes));
                  setState(() => _showSleepTimerMenu = false);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Sleep timer set for $minutes minutes'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$minutes min',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<PlayerBloc>().add(const CancelSleepTimerEvent());
                setState(() => _showSleepTimerMenu = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sleep timer cancelled'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.cancel),
              label: const Text('Cancel Timer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.errorColor,
                side: const BorderSide(color: AppTheme.errorColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDisplay(PlayerState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Current position - show seek position when seeking, otherwise show actual position
          Text(
            _formatDuration(
              _isSeeking && _seekPosition != null
                  ? Duration(seconds: _seekPosition!.toInt())
                  : state.position,
            ),
            style: TextStyle(
              color: _isSeeking ? AppTheme.primaryColor : AppTheme.textSecondaryColor,
              fontSize: 14,
              fontWeight: _isSeeking ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          // Total duration
          Text(
            _formatDuration(state.duration ?? Duration.zero),
            style: const TextStyle(
              color: AppTheme.textSecondaryColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '$hours:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }

  void _showSkipIntervalPicker(BuildContext context, {required bool isForward}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.richBlack,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isForward ? 'Skip Forward Interval' : 'Skip Backward Interval',
              style: const TextStyle(
                color: AppTheme.pureWhite,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _skipIntervalOptions.map((seconds) {
                final isSelected = isForward
                    ? seconds == _skipForwardSeconds
                    : seconds == _skipBackwardSeconds;
                return ChoiceChip(
                  label: Text('$seconds sec'),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (isForward) {
                        _skipForwardSeconds = seconds;
                      } else {
                        _skipBackwardSeconds = seconds;
                      }
                    });
                    Navigator.pop(context);
                  },
                  selectedColor: AppTheme.accentBlue,
                  backgroundColor: AppTheme.darkGray,
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.pureWhite : AppTheme.lightGray,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _addBookmark(BuildContext context, Duration position) {
    setState(() {
      if (!_bookmarks.contains(position)) {
        _bookmarks.add(position);
        _bookmarks.sort();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Bookmark added at ${_formatDuration(position)}'),
        backgroundColor: AppTheme.successColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showBookmarks(BuildContext context, PlayerState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.richBlack,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bookmarks',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: AppTheme.accentBlue),
                  onPressed: () {
                    Navigator.pop(context);
                    _addBookmark(context, state.position);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_bookmarks.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No bookmarks yet',
                    style: TextStyle(color: AppTheme.lightGray),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                itemCount: _bookmarks.length,
                itemBuilder: (context, index) {
                  final bookmark = _bookmarks[index];
                  return ListTile(
                    leading: const Icon(Icons.bookmark, color: AppTheme.accentBlue),
                    title: Text(
                      _formatDuration(bookmark),
                      style: const TextStyle(color: AppTheme.pureWhite),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                      onPressed: () {
                        setState(() {
                          _bookmarks.removeAt(index);
                        });
                        Navigator.pop(context);
                      },
                    ),
                    onTap: () {
                      context.read<PlayerBloc>().add(SeekEvent(bookmark));
                      Navigator.pop(context);
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
