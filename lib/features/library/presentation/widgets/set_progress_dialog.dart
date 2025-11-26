import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book.dart';

class SetProgressDialog extends StatefulWidget {
  final Book book;
  final double? currentProgress; // 0.0 to 1.0
  final String? currentPosition; // e.g., "page 150"

  const SetProgressDialog({
    super.key,
    required this.book,
    this.currentProgress,
    this.currentPosition,
  });

  @override
  State<SetProgressDialog> createState() => _SetProgressDialogState();
}

class _SetProgressDialogState extends State<SetProgressDialog> {
  late TextEditingController _currentPageController;
  late TextEditingController _progressPercentageController;
  bool _usePageProgress = true;

  @override
  void initState() {
    super.initState();
    
    _currentPageController = TextEditingController();
    _progressPercentageController = TextEditingController();

    // Initialize with current progress if available
    if (widget.currentProgress != null) {
      final percentage = (widget.currentProgress! * 100).clamp(0, 100);
      _progressPercentageController.text = percentage.toStringAsFixed(1);

      // Try to extract page number from position
      if (widget.currentPosition != null && widget.currentPosition!.startsWith('page ')) {
        final pageStr = widget.currentPosition!.substring(5);
        final pageNum = int.tryParse(pageStr);
        if (pageNum != null) {
          _currentPageController.text = pageNum.toString();
        }
      } else if (widget.book.pageCount != null) {
        // Calculate page from percentage
        final currentPage = (widget.book.pageCount! * widget.currentProgress!).round();
        _currentPageController.text = currentPage.toString();
      }
    }
  }

  @override
  void dispose() {
    _currentPageController.dispose();
    _progressPercentageController.dispose();
    super.dispose();
  }

  void _updateProgressFromPage() {
    final currentPage = int.tryParse(_currentPageController.text);
    final totalPages = widget.book.pageCount;

    if (currentPage != null && totalPages != null && totalPages > 0) {
      final percentage = (currentPage / totalPages * 100).clamp(0, 100);
      _progressPercentageController.text = percentage.toStringAsFixed(1);
    }
  }

  void _updateProgressFromPercentage() {
    final percentage = double.tryParse(_progressPercentageController.text);
    final totalPages = widget.book.pageCount;

    if (percentage != null && totalPages != null && totalPages > 0) {
      final currentPage = (totalPages * percentage / 100).round().clamp(0, totalPages);
      _currentPageController.text = currentPage.toString();
    }
  }

  void _saveProgress() {
    final percentage = double.tryParse(_progressPercentageController.text);
    final currentPage = int.tryParse(_currentPageController.text);

    if (percentage == null || percentage < 0 || percentage > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid percentage (0-100)'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    String position = '';
    if (currentPage != null && currentPage > 0) {
      position = 'page $currentPage';
    }

    Navigator.of(context).pop({
      'position': position,
      'progressPercentage': percentage / 100, // Convert to 0.0-1.0 range
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.charcoal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  color: AppTheme.accentBlue,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Set Reading Progress',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppTheme.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppTheme.lightGray),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              widget.book.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightGray,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            _buildProgressToggleButton('Pages', true),
            const SizedBox(height: 4),
            _buildProgressToggleButton('Percent', false),
            const SizedBox(height: 20),
            if (_usePageProgress) ...[
              if (widget.book.pageCount != null) ...[
                TextField(
                  controller: _currentPageController,
                  decoration: InputDecoration(
                    labelText: 'Current Page',
                    hintText: 'Enter current page number',
                    suffixText: 'of ${widget.book.pageCount}',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: AppTheme.darkGray,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _updateProgressFromPage(),
                ),
                const SizedBox(height: 12),
                if (_progressPercentageController.text.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.accentBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.accentBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Progress: ${_progressPercentageController.text}%',
                          style: const TextStyle(
                            color: AppTheme.accentBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.warningColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.warningColor.withOpacity(0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: AppTheme.warningColor,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Page count not available. Please use percentage instead.',
                          style: TextStyle(
                            color: AppTheme.warningColor,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ] else ...[
              TextField(
                controller: _progressPercentageController,
                decoration: InputDecoration(
                  labelText: 'Progress Percentage',
                  hintText: 'Enter percentage (0-100)',
                  suffixText: '%',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: AppTheme.darkGray,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                onChanged: (_) => _updateProgressFromPercentage(),
              ),
              const SizedBox(height: 12),
              if (_currentPageController.text.isNotEmpty && widget.book.pageCount != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentBlue.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppTheme.accentBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Page ${_currentPageController.text} of ${widget.book.pageCount}',
                        style: const TextStyle(
                          color: AppTheme.accentBlue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _saveProgress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentBlue,
                    foregroundColor: AppTheme.pureWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Save Progress'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressToggleButton(String label, bool isPages) {
    final isSelected = _usePageProgress == isPages;
    
    return InkWell(
      onTap: () {
        setState(() {
          _usePageProgress = isPages;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentBlue : AppTheme.darkGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppTheme.accentBlue : AppTheme.slateGray,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isPages ? Icons.menu_book : Icons.percent,
              color: isSelected ? AppTheme.pureWhite : AppTheme.lightGray,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppTheme.pureWhite : AppTheme.lightGray,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppTheme.pureWhite,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

