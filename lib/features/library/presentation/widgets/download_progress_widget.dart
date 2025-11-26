import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Widget to display download progress
class DownloadProgressWidget extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final VoidCallback? onCancel;
  final bool isDownloading;
  final String? errorMessage;

  const DownloadProgressWidget({
    super.key,
    required this.progress,
    this.onCancel,
    this.isDownloading = true,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      return _buildErrorState(context);
    }

    if (!isDownloading) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.gray12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.gray10, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.download,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Downloading...',
                style: TextStyle(
                  color: AppTheme.gray2,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: AppTheme.gray4,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  color: AppTheme.gray4,
                  onPressed: onCancel,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.gray10,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryColor,
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.gray12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[400],
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              errorMessage!,
              style: TextStyle(
                color: Colors.red[400],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact download button with progress indicator
class DownloadButton extends StatelessWidget {
  final bool isDownloaded;
  final bool isDownloading;
  final double? progress;
  final VoidCallback? onDownload;
  final VoidCallback? onCancel;
  final VoidCallback? onOpen;

  const DownloadButton({
    super.key,
    required this.isDownloaded,
    required this.isDownloading,
    this.progress,
    this.onDownload,
    this.onCancel,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    if (isDownloaded) {
      return _buildDownloadedButton(context);
    }

    if (isDownloading) {
      return _buildDownloadingButton(context);
    }

    return _buildDownloadButton(context);
  }

  Widget _buildDownloadButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onDownload,
      icon: const Icon(Icons.download, size: 20),
      label: const Text('Download'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildDownloadingButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.gray12,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.gray10, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            progress != null 
                ? '${(progress! * 100).toStringAsFixed(0)}%'
                : 'Downloading...',
            style: const TextStyle(
              color: AppTheme.gray2,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (onCancel != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              color: AppTheme.gray4,
              onPressed: onCancel,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDownloadedButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onOpen,
      icon: const Icon(Icons.check_circle, size: 20),
      label: const Text('Downloaded'),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.gray11,
        foregroundColor: AppTheme.gray2,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

/// Download queue item widget
class DownloadQueueItem extends StatelessWidget {
  final String title;
  final double progress;
  final VoidCallback? onCancel;

  const DownloadQueueItem({
    super.key,
    required this.title,
    required this.progress,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.gray12,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.gray10, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.gray2,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: AppTheme.gray4,
                  fontSize: 12,
                ),
              ),
              if (onCancel != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close, size: 16),
                  color: AppTheme.gray4,
                  onPressed: onCancel,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.gray10,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryColor,
              ),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}

