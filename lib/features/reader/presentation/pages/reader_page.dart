import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../library/domain/entities/book.dart';
import '../bloc/reader_bloc.dart';
import '../bloc/reader_event.dart';
import '../bloc/reader_state.dart';
import '../widgets/reader_controls.dart';
import '../widgets/high_performance_epub_reader.dart';
import '../widgets/page_flip_epub_reader.dart';

class ReaderPage extends StatelessWidget {
  final Book book;

  const ReaderPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ReaderBloc>()
        ..add(InitializeReaderEvent(
          bookId: book.id,
          epubPath: book.filePath ?? '',
        )),
      child: ReaderView(book: book),
    );
  }
}

class ReaderView extends StatefulWidget {
  final Book book;

  const ReaderView({super.key, required this.book});

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  bool _showControls = false;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) {
          // Save progress before leaving
          context.read<ReaderBloc>().add(const SaveProgressEvent());
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: BlocBuilder<ReaderBloc, ReaderState>(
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

            return Stack(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showControls = !_showControls;
                    });
                  },
                  child: _buildEpubViewer(state),
                ),
                if (_showControls) ...[
                  _buildTopBar(),
                  _buildBottomControls(state),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEpubViewer(ReaderState state) {
    // Check if EPUB file is available
    if (widget.book.filePath == null || widget.book.filePath!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: AppTheme.textSecondaryColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No EPUB file available',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Please upload an EPUB file when creating the book',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    // Use appropriate reader based on reading mode
    if (state.readingMode == ReadingMode.pageFlip) {
      return PageFlipEpubReader(
        epubPath: widget.book.filePath!,
        fontSize: state.fontSize,
        brightness: state.brightness,
        isDarkMode: Theme.of(context).brightness == Brightness.dark,
        initialPosition: state.currentPosition,
        onProgressChanged: (currentPage, totalPages) {
          final progress = totalPages > 0 ? currentPage / totalPages : 0.0;
          context.read<ReaderBloc>().add(UpdateProgressEvent(progress));
        },
        onPositionChanged: (position) {
          context.read<ReaderBloc>().add(UpdatePositionEvent(position));
        },
      );
    } else {
      return HighPerformanceEpubReader(
        epubPath: widget.book.filePath!,
        fontSize: state.fontSize,
        brightness: state.brightness,
        isDarkMode: Theme.of(context).brightness == Brightness.dark,
        initialPosition: state.currentPosition,
        onProgressChanged: (currentPage, totalPages) {
          final progress = totalPages > 0 ? currentPage / totalPages : 0.0;
          context.read<ReaderBloc>().add(UpdateProgressEvent(progress));
        },
        onPositionChanged: (position) {
          context.read<ReaderBloc>().add(UpdatePositionEvent(position));
        },
      );
    }
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.7),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    context.read<ReaderBloc>().add(const SaveProgressEvent());
                    Navigator.of(context).pop();
                  },
                ),
                Expanded(
                  child: Text(
                    widget.book.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(ReaderState state) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: ReaderControls(
        fontSize: state.fontSize,
        brightness: state.brightness,
        readingMode: state.readingMode,
        onFontSizeChanged: (size) {
          context.read<ReaderBloc>().add(UpdateFontSizeEvent(size));
        },
        onBrightnessChanged: (brightness) {
          context.read<ReaderBloc>().add(UpdateBrightnessEvent(brightness));
        },
        onToggleReadingMode: () {
          context.read<ReaderBloc>().add(const ToggleReadingModeEvent());
        },
      ),
    );
  }
}

