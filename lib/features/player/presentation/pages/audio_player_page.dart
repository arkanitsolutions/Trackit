import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../library/domain/entities/audiobook.dart';
import '../bloc/player_bloc.dart';
import '../bloc/player_event.dart';
import '../bloc/player_state.dart';

class AudioPlayerPage extends StatelessWidget {
  final AudioBook audiobook;

  const AudioPlayerPage({super.key, required this.audiobook});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PlayerBloc>()
        ..add(InitializePlayerEvent(
          audiobookId: audiobook.id,
          audioUrl: audiobook.fileUrl ?? '',
        )),
      child: AudioPlayerView(audiobook: audiobook),
    );
  }
}

class AudioPlayerView extends StatelessWidget {
  final AudioBook audiobook;

  const AudioPlayerView({super.key, required this.audiobook});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Now Playing'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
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
                  Text(state.error!),
                ],
              ),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  _buildCoverArt(),
                  const SizedBox(height: 32),
                  _buildTitle(),
                  const SizedBox(height: 8),
                  _buildAuthor(),
                  const Spacer(),
                  _buildProgressBar(context, state),
                  const SizedBox(height: 32),
                  _buildControls(context, state),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCoverArt() {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: audiobook.coverUrl != null
            ? CachedNetworkImage(
                imageUrl: audiobook.coverUrl!,
                fit: BoxFit.cover,
              )
            : Container(
                color: AppTheme.cardColor,
                child: const Icon(
                  Icons.headphones,
                  size: 100,
                  color: AppTheme.textSecondaryColor,
                ),
              ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      audiobook.title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimaryColor,
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildAuthor() {
    return Text(
      audiobook.author ?? 'Unknown Author',
      style: const TextStyle(
        fontSize: 16,
        color: AppTheme.textSecondaryColor,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildProgressBar(BuildContext context, PlayerState state) {
    return Column(
      children: [
        Slider(
          value: state.progress.clamp(0.0, 1.0),
          onChanged: (value) {
            if (state.duration != null) {
              final position = Duration(
                seconds: (value * state.duration!.inSeconds).round(),
              );
              context.read<PlayerBloc>().add(SeekEvent(position));
            }
          },
          activeColor: AppTheme.primaryColor,
          inactiveColor: AppTheme.textSecondaryColor.withOpacity(0.3),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(state.position),
                style: const TextStyle(
                  color: AppTheme.textSecondaryColor,
                  fontSize: 12,
                ),
              ),
              Text(
                _formatDuration(state.duration ?? Duration.zero),
                style: const TextStyle(
                  color: AppTheme.textSecondaryColor,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, PlayerState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.replay_10),
          iconSize: 40,
          color: AppTheme.textPrimaryColor,
          onPressed: () {
            final newPosition = state.position - const Duration(seconds: 10);
            context.read<PlayerBloc>().add(SeekEvent(
                  newPosition.isNegative ? Duration.zero : newPosition,
                ));
          },
        ),
        const SizedBox(width: 24),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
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
            ),
            color: Colors.white,
            onPressed: () {
              if (state.isPlaying) {
                context.read<PlayerBloc>().add(const PauseEvent());
              } else {
                context.read<PlayerBloc>().add(const PlayEvent());
              }
            },
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          icon: const Icon(Icons.forward_10),
          iconSize: 40,
          color: AppTheme.textPrimaryColor,
          onPressed: () {
            if (state.duration != null) {
              final newPosition = state.position + const Duration(seconds: 10);
              context.read<PlayerBloc>().add(SeekEvent(
                    newPosition > state.duration!
                        ? state.duration!
                        : newPosition,
                  ));
            }
          },
        ),
      ],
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
}

