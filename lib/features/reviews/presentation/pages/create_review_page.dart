import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/review.dart';
import '../bloc/reviews_bloc.dart';
import '../bloc/reviews_event.dart';
import '../bloc/reviews_state.dart';

class CreateReviewPage extends StatefulWidget {
  final String mediaId;
  final String mediaTitle;
  final String mediaType;
  final Review? existingReview;

  const CreateReviewPage({
    super.key,
    required this.mediaId,
    required this.mediaTitle,
    required this.mediaType,
    this.existingReview,
  });

  @override
  State<CreateReviewPage> createState() => _CreateReviewPageState();
}

class _CreateReviewPageState extends State<CreateReviewPage> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();
  final _tagController = TextEditingController();
  
  double _rating = 0.0;
  List<String> _tags = [];
  bool _isSpoiler = false;
  bool _isPublic = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingReview != null) {
      _rating = widget.existingReview!.rating;
      _reviewController.text = widget.existingReview!.reviewText ?? '';
      _tags = List.from(widget.existingReview!.tags);
      _isSpoiler = widget.existingReview!.isSpoiler;
      _isPublic = widget.existingReview!.isPublic;
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ReviewsBloc>(),
      child: Scaffold(
        backgroundColor: AppTheme.deepCharcoal,
        appBar: AppBar(
          backgroundColor: AppTheme.charcoal,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: AppTheme.pureWhite),
            onPressed: () => context.pop(),
          ),
          title: Text(
            widget.existingReview != null ? 'Edit Review' : 'Write Review',
            style: const TextStyle(
              color: AppTheme.pureWhite,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            BlocConsumer<ReviewsBloc, ReviewsState>(
              listener: (context, state) {
                if (state is ReviewCreated || state is ReviewUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        widget.existingReview != null
                            ? 'Review updated successfully!'
                            : 'Review created successfully!',
                      ),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                  context.pop();
                } else if (state is ReviewsError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return TextButton(
                  onPressed: state is ReviewsLoading ? null : _saveReview,
                  child: state is ReviewsLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.pureWhite,
                          ),
                        )
                      : const Text(
                          'Save',
                          style: TextStyle(
                            color: AppTheme.accentBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                );
              },
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Media Title
              Text(
                widget.mediaTitle,
                style: const TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.mediaType.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.accentBlue,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // Rating
              const Text(
                'Rating',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    iconSize: 48,
                    onPressed: () {
                      setState(() {
                        _rating = (index + 1).toDouble();
                      });
                    },
                    icon: Icon(
                      index < _rating.floor()
                          ? Icons.star
                          : Icons.star_border,
                      color: AppTheme.accentGold,
                    ),
                  );
                }),
              ),
              Center(
                child: Text(
                  _rating > 0 ? '${_rating.toStringAsFixed(1)} / 5.0' : 'Tap to rate',
                  style: TextStyle(
                    color: _rating > 0 ? AppTheme.pureWhite : AppTheme.slateGray,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Review Text
              const Text(
                'Review',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reviewController,
                maxLines: 8,
                style: const TextStyle(color: AppTheme.pureWhite),
                decoration: InputDecoration(
                  hintText: 'Share your thoughts...',
                  hintStyle: const TextStyle(color: AppTheme.slateGray),
                  filled: true,
                  fillColor: AppTheme.charcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.accentBlue),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tags
              const Text(
                'Tags',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tagController,
                      style: const TextStyle(color: AppTheme.pureWhite),
                      decoration: InputDecoration(
                        hintText: 'Add a tag',
                        hintStyle: const TextStyle(color: AppTheme.slateGray),
                        filled: true,
                        fillColor: AppTheme.charcoal,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: AppTheme.slateGray.withOpacity(0.3)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.accentBlue),
                        ),
                      ),
                      onFieldSubmitted: (value) {
                        if (value.isNotEmpty && !_tags.contains(value)) {
                          setState(() {
                            _tags.add(value);
                            _tagController.clear();
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      final value = _tagController.text;
                      if (value.isNotEmpty && !_tags.contains(value)) {
                        setState(() {
                          _tags.add(value);
                          _tagController.clear();
                        });
                      }
                    },
                    icon: const Icon(Icons.add, color: AppTheme.accentBlue),
                  ),
                ],
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tags.map((tag) {
                    return Chip(
                      label: Text(tag),
                      deleteIcon: const Icon(Icons.close, size: 18),
                      onDeleted: () {
                        setState(() {
                          _tags.remove(tag);
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 24),

              // Options
              SwitchListTile(
                title: const Text('Contains Spoilers', style: TextStyle(color: AppTheme.pureWhite)),
                subtitle: const Text('Warn others about spoilers', style: TextStyle(color: AppTheme.slateGray)),
                value: _isSpoiler,
                onChanged: (value) => setState(() => _isSpoiler = value),
                activeColor: AppTheme.accentBlue,
              ),
              SwitchListTile(
                title: const Text('Make Public', style: TextStyle(color: AppTheme.pureWhite)),
                subtitle: const Text('Share with others', style: TextStyle(color: AppTheme.slateGray)),
                value: _isPublic,
                onChanged: (value) => setState(() => _isPublic = value),
                activeColor: AppTheme.accentBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveReview() {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a rating'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final review = Review(
      id: widget.existingReview?.id ?? const Uuid().v4(),
      mediaId: widget.mediaId,
      mediaTitle: widget.mediaTitle,
      mediaType: widget.mediaType,
      rating: _rating,
      reviewText: _reviewController.text.isEmpty ? null : _reviewController.text,
      createdAt: widget.existingReview?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      tags: _tags,
      isSpoiler: _isSpoiler,
      isPublic: _isPublic,
    );

    if (widget.existingReview != null) {
      context.read<ReviewsBloc>().add(UpdateReviewEvent(review));
    } else {
      context.read<ReviewsBloc>().add(CreateReviewEvent(review));
    }
  }
}

