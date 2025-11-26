import 'dart:io';
import 'package:epub_parser/epub_parser.dart';
import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;

/// High-performance EPUB reader widget using flutter_html for rendering
class HighPerformanceEpubReader extends StatefulWidget {
  final String epubPath;
  final double fontSize;
  final double brightness;
  final bool isDarkMode;
  final Function(int currentPage, int totalPages)? onProgressChanged;
  final Function(String position)? onPositionChanged;
  final String? initialPosition;

  const HighPerformanceEpubReader({
    super.key,
    required this.epubPath,
    this.fontSize = 18.0,
    this.brightness = 1.0,
    this.isDarkMode = false,
    this.onProgressChanged,
    this.onPositionChanged,
    this.initialPosition,
  });

  @override
  State<HighPerformanceEpubReader> createState() => _HighPerformanceEpubReaderState();
}

class _HighPerformanceEpubReaderState extends State<HighPerformanceEpubReader> {
  EpubBook? _epubBook;
  List<EpubChapter> _chapters = [];
  int _currentChapterIndex = 0;
  bool _isLoading = true;
  String? _error;
  String _currentChapterHtml = '';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadEpubBook();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadEpubBook() async {
    try {
      debugPrint('Loading EPUB from: ${widget.epubPath}');

      // Load EPUB file
      final file = File(widget.epubPath);
      if (!await file.exists()) {
        throw Exception('EPUB file not found');
      }

      final bytes = await file.readAsBytes();
      _epubBook = await EpubReader.readBook(bytes);

      debugPrint('EPUB loaded successfully');
      debugPrint('Title: ${_epubBook!.Title}');
      debugPrint('Author: ${_epubBook!.Author}');

      // Extract chapters
      _chapters = _epubBook!.Chapters ?? [];
      debugPrint('Total chapters: ${_chapters.length}');

      if (_chapters.isEmpty) {
        // If no chapters, try to get content from HTML files
        final htmlFiles = _epubBook!.Content?.Html;
        debugPrint('HTML files count: ${htmlFiles?.length ?? 0}');

        if (htmlFiles != null && htmlFiles.isNotEmpty) {
          // Create a single chapter from all HTML content
          final allHtml = htmlFiles.values
              .map((file) => file.Content ?? '')
              .where((content) => content.isNotEmpty)
              .join('\n<hr/>\n');

          if (allHtml.isNotEmpty) {
            _currentChapterHtml = allHtml;
            debugPrint('Loaded HTML content, length: ${allHtml.length}');
          } else {
            throw Exception('No readable content found in EPUB');
          }
        } else {
          throw Exception('No chapters or HTML content found');
        }
      } else {
        // Load first chapter
        await _loadChapter(0);
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Notify progress
        widget.onProgressChanged?.call(1, _chapters.isEmpty ? 1 : _chapters.length);
      }
    } catch (e) {
      debugPrint('Error loading EPUB: $e');
      if (mounted) {
        setState(() {
          _error = 'Failed to load EPUB: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadChapter(int index) async {
    if (index < 0 || index >= _chapters.length) return;

    try {
      final chapter = _chapters[index];
      debugPrint('Loading chapter $index: ${chapter.Title}');

      // Get chapter HTML content
      String? htmlContent = chapter.HtmlContent;

      if (htmlContent == null || htmlContent.isEmpty) {
        debugPrint('Chapter HTML content is empty, trying anchor...');
        // Try to get content from anchor
        final anchor = chapter.Anchor;
        if (anchor != null) {
          final htmlFiles = _epubBook!.Content?.Html;
          if (htmlFiles != null && htmlFiles.containsKey(anchor)) {
            htmlContent = htmlFiles[anchor]?.Content;
          }
        }
      }

      if (htmlContent != null && htmlContent.isNotEmpty) {
        if (mounted) {
          setState(() {
            _currentChapterIndex = index;
            _currentChapterHtml = htmlContent!;
          });

          // Scroll to top
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(0);
          }

          // Notify progress
          widget.onProgressChanged?.call(index + 1, _chapters.length);
          widget.onPositionChanged?.call('chapter_$index');
        }
      } else {
        debugPrint('No content found for chapter $index');
      }
    } catch (e) {
      debugPrint('Error loading chapter: $e');
    }
  }

  void _goToPreviousChapter() {
    if (_currentChapterIndex > 0) {
      _loadChapter(_currentChapterIndex - 1);
    }
  }

  void _goToNextChapter() {
    if (_currentChapterIndex < _chapters.length - 1) {
      _loadChapter(_currentChapterIndex + 1);
    }
  }

  String _parseHtmlToText(String htmlContent) {
    if (htmlContent.isEmpty) return '';

    try {
      final document = html_parser.parse(htmlContent);
      return document.body?.text ?? '';
    } catch (e) {
      debugPrint('Error parsing HTML: $e');
      return htmlContent;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _error = null;
                  });
                  _loadEpubBook();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final bgColor = widget.isDarkMode ? const Color(0xFF1a1a1a) : Colors.white;
    final textColor = widget.isDarkMode ? const Color(0xFFe0e0e0) : Colors.black;

    return Container(
      color: bgColor,
      child: Column(
        children: [
          // Chapter navigation bar
          if (_chapters.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: widget.isDarkMode ? Colors.grey[900] : Colors.grey[200],
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _currentChapterIndex > 0 ? _goToPreviousChapter : null,
                  ),
                  Expanded(
                    child: Text(
                      _chapters.isNotEmpty && _currentChapterIndex < _chapters.length
                          ? _chapters[_currentChapterIndex].Title ?? 'Chapter ${_currentChapterIndex + 1}'
                          : 'Reading',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _currentChapterIndex < _chapters.length - 1 ? _goToNextChapter : null,
                  ),
                ],
              ),
            ),

          // Content area
          Expanded(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(1 - (1 - widget.brightness)),
                BlendMode.modulate,
              ),
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  _parseHtmlToText(_currentChapterHtml),
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    color: textColor,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

