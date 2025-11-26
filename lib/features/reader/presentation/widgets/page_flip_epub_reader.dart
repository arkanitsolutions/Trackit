import 'dart:io';
import 'package:epub_parser/epub_parser.dart';
import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html_parser;

/// Custom page flip EPUB reader with smooth animations using PageView
class PageFlipEpubReader extends StatefulWidget {
  final String epubPath;
  final double fontSize;
  final double brightness;
  final bool isDarkMode;
  final Function(int currentPage, int totalPages)? onProgressChanged;
  final Function(String position)? onPositionChanged;
  final String? initialPosition;

  const PageFlipEpubReader({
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
  State<PageFlipEpubReader> createState() => _PageFlipEpubReaderState();
}

class _PageFlipEpubReaderState extends State<PageFlipEpubReader> {
  EpubBook? _epubBook;
  List<EpubChapter> _chapters = [];
  final List<String> _pages = [];
  int _currentPageIndex = 0;
  bool _isLoading = true;
  String? _error;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _loadEpubBook();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadEpubBook() async {
    try {
      debugPrint('Loading EPUB from: ${widget.epubPath}');

      final file = File(widget.epubPath);
      if (!await file.exists()) {
        throw Exception('EPUB file not found');
      }

      final bytes = await file.readAsBytes();
      _epubBook = await EpubReader.readBook(bytes);

      debugPrint('EPUB loaded successfully');

      // Extract chapters
      _chapters = _epubBook!.Chapters ?? [];
      debugPrint('Total chapters: ${_chapters.length}');

      // Convert chapters to pages
      await _convertChaptersToPages();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        widget.onProgressChanged?.call(1, _pages.length);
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

  Future<void> _convertChaptersToPages() async {
    _pages.clear();

    if (_chapters.isEmpty) {
      // If no chapters, try to get content from HTML files
      final htmlFiles = _epubBook!.Content?.Html;
      if (htmlFiles != null && htmlFiles.isNotEmpty) {
        for (var htmlFile in htmlFiles.values) {
          final content = htmlFile.Content ?? '';
          if (content.isNotEmpty) {
            final text = _parseHtmlToText(content);
            // Split into pages (approximately 1000 characters per page)
            final pageTexts = _splitTextIntoPages(text, 1000);
            _pages.addAll(pageTexts);
          }
        }
      }
    } else {
      // Process each chapter
      for (var chapter in _chapters) {
        String? htmlContent = chapter.HtmlContent;

        if (htmlContent == null || htmlContent.isEmpty) {
          final anchor = chapter.Anchor;
          if (anchor != null) {
            final htmlFiles = _epubBook!.Content?.Html;
            if (htmlFiles != null && htmlFiles.containsKey(anchor)) {
              htmlContent = htmlFiles[anchor]?.Content;
            }
          }
        }

        if (htmlContent != null && htmlContent.isNotEmpty) {
          final text = _parseHtmlToText(htmlContent);
          // Split into pages
          final pageTexts = _splitTextIntoPages(text, 1000);
          _pages.addAll(pageTexts);
        }
      }
    }

    debugPrint('Total pages created: ${_pages.length}');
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

  List<String> _splitTextIntoPages(String text, int charsPerPage) {
    final pages = <String>[];
    final words = text.split(' ');
    final buffer = StringBuffer();
    int charCount = 0;

    for (var word in words) {
      if (charCount + word.length > charsPerPage && buffer.isNotEmpty) {
        pages.add(buffer.toString().trim());
        buffer.clear();
        charCount = 0;
      }
      buffer.write('$word ');
      charCount += word.length + 1;
    }

    if (buffer.isNotEmpty) {
      pages.add(buffer.toString().trim());
    }

    return pages;
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPageIndex = index;
    });
    widget.onProgressChanged?.call(index + 1, _pages.length);
    widget.onPositionChanged?.call('page_$index');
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

    if (_pages.isEmpty) {
      return const Center(
        child: Text('No content available'),
      );
    }

    final bgColor = widget.isDarkMode ? const Color(0xFF1a1a1a) : Colors.white;
    final textColor = widget.isDarkMode ? const Color(0xFFe0e0e0) : Colors.black;

    return Container(
      color: bgColor,
      child: Column(
        children: [
          // Page indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: widget.isDarkMode ? Colors.grey[900] : Colors.grey[200],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Page ${_currentPageIndex + 1} of ${_pages.length}',
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
                Text(
                  '${((_currentPageIndex + 1) / _pages.length * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),

          // Custom page flip widget using PageView
          Expanded(
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(1 - (1 - widget.brightness)),
                BlendMode.modulate,
              ),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length + 1, // +1 for "End of Book" page
                itemBuilder: (context, index) {
                  if (index >= _pages.length) {
                    // Last page - "End of Book"
                    return Container(
                      color: bgColor,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 64,
                              color: textColor.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'End of Book',
                              style: TextStyle(
                                fontSize: 24,
                                color: textColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _epubBook?.Title ?? '',
                              style: TextStyle(
                                fontSize: 16,
                                color: textColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Regular page
                  return GestureDetector(
                    onTapUp: (details) {
                      final width = MediaQuery.of(context).size.width;
                      if (details.localPosition.dx < width / 3) {
                        // Tap on left third - previous page
                        if (_currentPageIndex > 0) {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      } else if (details.localPosition.dx > width * 2 / 3) {
                        // Tap on right third - next page
                        if (_currentPageIndex < _pages.length) {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      }
                    },
                    child: Container(
                      color: bgColor,
                      padding: const EdgeInsets.all(24),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _pages[index],
                          style: TextStyle(
                            fontSize: widget.fontSize,
                            color: textColor,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

