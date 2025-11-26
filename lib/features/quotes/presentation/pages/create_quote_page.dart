import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/quote.dart';
import '../bloc/quotes_bloc.dart';
import '../bloc/quotes_event.dart';
import '../bloc/quotes_state.dart';

class CreateQuotePage extends StatefulWidget {
  final String? mediaId;
  final String? mediaTitle;
  final Quote? existingQuote;

  const CreateQuotePage({
    super.key,
    this.mediaId,
    this.mediaTitle,
    this.existingQuote,
  });

  @override
  State<CreateQuotePage> createState() => _CreateQuotePageState();
}

class _CreateQuotePageState extends State<CreateQuotePage> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  final _noteController = TextEditingController();
  final _pageController = TextEditingController();
  final _chapterController = TextEditingController();
  final _tagController = TextEditingController();
  final List<String> _tags = [];
  String? _selectedColor;
  bool _isFavorite = false;

  final List<String> _highlightColors = [
    'yellow',
    'green',
    'blue',
    'pink',
    'orange',
    'purple',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingQuote != null) {
      _textController.text = widget.existingQuote!.text;
      _noteController.text = widget.existingQuote!.note ?? '';
      _pageController.text = widget.existingQuote!.pageNumber ?? '';
      _chapterController.text = widget.existingQuote!.chapter ?? '';
      _tags.addAll(widget.existingQuote!.tags);
      _selectedColor = widget.existingQuote!.color;
      _isFavorite = widget.existingQuote!.isFavorite;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _noteController.dispose();
    _pageController.dispose();
    _chapterController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingQuote != null;

    return BlocProvider(
      create: (_) => getIt<QuotesBloc>(),
      child: BlocListener<QuotesBloc, QuotesState>(
        listener: (context, state) {
          if (state is QuoteCreated || state is QuoteUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isEditing ? 'Quote updated!' : 'Quote added!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            context.pop();
          } else if (state is QuotesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: AppTheme.deepCharcoal,
          appBar: AppBar(
            backgroundColor: AppTheme.charcoal,
            title: Text(isEditing ? 'Edit Quote' : 'Add Quote'),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? AppTheme.accentPink : AppTheme.pureWhite,
                ),
                onPressed: () {
                  setState(() => _isFavorite = !_isFavorite);
                },
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Quote text
                TextFormField(
                  controller: _textController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Quote Text *',
                    hintText: 'Enter the quote...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the quote text';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Note
                TextFormField(
                  controller: _noteController,
                  style: const TextStyle(color: AppTheme.pureWhite),
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    hintText: 'Add your thoughts...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),

                // Page and Chapter
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _pageController,
                        style: const TextStyle(color: AppTheme.pureWhite),
                        decoration: const InputDecoration(
                          labelText: 'Page',
                          hintText: 'e.g., 42',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _chapterController,
                        style: const TextStyle(color: AppTheme.pureWhite),
                        decoration: const InputDecoration(
                          labelText: 'Chapter',
                          hintText: 'e.g., Chapter 5',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Highlight color
                const Text(
                  'Highlight Color',
                  style: TextStyle(
                    color: AppTheme.paleGray,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: _highlightColors.map((color) {
                    final isSelected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColor = isSelected ? null : color;
                        });
                      },
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _getColorFromName(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppTheme.pureWhite : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: AppTheme.pureWhite)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Tags
                const Text(
                  'Tags',
                  style: TextStyle(
                    color: AppTheme.paleGray,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ..._tags.map((tag) => Chip(
                          label: Text(tag),
                          backgroundColor: AppTheme.accentBlue.withOpacity(0.2),
                          labelStyle: const TextStyle(color: AppTheme.accentBlue),
                          deleteIcon: const Icon(Icons.close, size: 18, color: AppTheme.accentBlue),
                          onDeleted: () {
                            setState(() => _tags.remove(tag));
                          },
                        )),
                    ActionChip(
                      label: const Text('+ Add Tag'),
                      backgroundColor: AppTheme.charcoal,
                      labelStyle: const TextStyle(color: AppTheme.accentBlue),
                      onPressed: _showAddTagDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Save button
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveQuote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isEditing ? 'Update Quote' : 'Save Quote',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getColorFromName(String name) {
    switch (name) {
      case 'yellow':
        return Colors.yellow.shade700;
      case 'green':
        return Colors.green.shade400;
      case 'blue':
        return Colors.blue.shade400;
      case 'pink':
        return Colors.pink.shade300;
      case 'orange':
        return Colors.orange.shade400;
      case 'purple':
        return Colors.purple.shade300;
      default:
        return Colors.yellow.shade700;
    }
  }

  void _showAddTagDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text('Add Tag', style: TextStyle(color: AppTheme.pureWhite)),
        content: TextField(
          controller: _tagController,
          style: const TextStyle(color: AppTheme.pureWhite),
          decoration: const InputDecoration(
            hintText: 'Enter tag name',
            hintStyle: TextStyle(color: AppTheme.slateGray),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_tagController.text.trim().isNotEmpty) {
                setState(() {
                  _tags.add(_tagController.text.trim());
                  _tagController.clear();
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _saveQuote() {
    if (!_formKey.currentState!.validate()) return;

    final quote = Quote(
      id: widget.existingQuote?.id ?? const Uuid().v4(),
      mediaId: widget.mediaId ?? widget.existingQuote?.mediaId ?? '',
      mediaTitle: widget.mediaTitle ?? widget.existingQuote?.mediaTitle ?? 'Unknown',
      text: _textController.text.trim(),
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      pageNumber: _pageController.text.trim().isEmpty ? null : _pageController.text.trim(),
      chapter: _chapterController.text.trim().isEmpty ? null : _chapterController.text.trim(),
      createdAt: widget.existingQuote?.createdAt ?? DateTime.now(),
      updatedAt: widget.existingQuote != null ? DateTime.now() : null,
      tags: _tags,
      isFavorite: _isFavorite,
      color: _selectedColor,
    );

    if (widget.existingQuote != null) {
      context.read<QuotesBloc>().add(UpdateQuote(quote));
    } else {
      context.read<QuotesBloc>().add(CreateQuote(quote));
    }
  }
}

