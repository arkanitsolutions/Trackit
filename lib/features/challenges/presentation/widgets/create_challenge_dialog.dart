import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/reading_challenge.dart';
import '../bloc/challenges_bloc.dart';
import '../bloc/challenges_event.dart';

class CreateChallengeDialog extends StatefulWidget {
  const CreateChallengeDialog({super.key});

  @override
  State<CreateChallengeDialog> createState() => _CreateChallengeDialogState();
}

class _CreateChallengeDialogState extends State<CreateChallengeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetController = TextEditingController();
  
  ChallengeType _selectedType = ChallengeType.yearly;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _setDefaultDates();
  }

  void _setDefaultDates() {
    final now = DateTime.now();
    switch (_selectedType) {
      case ChallengeType.yearly:
        _startDate = DateTime(now.year, 1, 1);
        _endDate = DateTime(now.year, 12, 31);
        _titleController.text = '${now.year} Reading Challenge';
        _descriptionController.text = 'Read books throughout ${now.year}';
        break;
      case ChallengeType.monthly:
        _startDate = DateTime(now.year, now.month, 1);
        _endDate = DateTime(now.year, now.month + 1, 0);
        _titleController.text = 'Monthly Reading Challenge';
        _descriptionController.text = 'Read books this month';
        break;
      case ChallengeType.custom:
        _startDate = now;
        _endDate = now.add(const Duration(days: 30));
        _titleController.text = 'Custom Reading Challenge';
        _descriptionController.text = 'Set your own reading goal';
        break;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.richBlack,
      title: const Text(
        'Create Reading Challenge',
        style: TextStyle(color: AppTheme.pureWhite),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Challenge Type',
                style: TextStyle(
                  color: AppTheme.lightGray,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ChallengeType>(
                value: _selectedType,
                dropdownColor: AppTheme.richBlack,
                style: const TextStyle(color: AppTheme.pureWhite),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppTheme.deepCharcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: ChallengeType.yearly,
                    child: Text('Yearly Challenge'),
                  ),
                  DropdownMenuItem(
                    value: ChallengeType.monthly,
                    child: Text('Monthly Challenge'),
                  ),
                  DropdownMenuItem(
                    value: ChallengeType.custom,
                    child: Text('Custom Challenge'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                      _setDefaultDates();
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                style: const TextStyle(color: AppTheme.pureWhite),
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: const TextStyle(color: AppTheme.lightGray),
                  filled: true,
                  fillColor: AppTheme.deepCharcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                style: const TextStyle(color: AppTheme.pureWhite),
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: const TextStyle(color: AppTheme.lightGray),
                  filled: true,
                  fillColor: AppTheme.deepCharcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _targetController,
                style: const TextStyle(color: AppTheme.pureWhite),
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Target (number of books)',
                  labelStyle: const TextStyle(color: AppTheme.lightGray),
                  filled: true,
                  fillColor: AppTheme.deepCharcoal,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a target';
                  }
                  final target = int.tryParse(value);
                  if (target == null || target <= 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Start Date',
                          style: TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectStartDate(context),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.deepCharcoal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _startDate != null
                                  ? '${_startDate!.month}/${_startDate!.day}/${_startDate!.year}'
                                  : 'Select date',
                              style: const TextStyle(color: AppTheme.pureWhite),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'End Date',
                          style: TextStyle(
                            color: AppTheme.lightGray,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectEndDate(context),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.deepCharcoal,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _endDate != null
                                  ? '${_endDate!.month}/${_endDate!.day}/${_endDate!.year}'
                                  : 'Select date',
                              style: const TextStyle(color: AppTheme.pureWhite),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppTheme.lightGray),
          ),
        ),
        ElevatedButton(
          onPressed: _createChallenge,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentBlue,
            foregroundColor: AppTheme.pureWhite,
          ),
          child: const Text('Create'),
        ),
      ],
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentBlue,
              surface: AppTheme.richBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: _startDate ?? DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.accentBlue,
              surface: AppTheme.richBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _createChallenge() {
    if (_formKey.currentState!.validate() && _startDate != null && _endDate != null) {
      const uuid = Uuid();
      final challenge = ReadingChallenge(
        id: uuid.v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        targetCount: int.parse(_targetController.text),
        currentCount: 0,
        startDate: _startDate!,
        endDate: _endDate!,
        type: _selectedType,
      );

      context.read<ChallengesBloc>().add(CreateChallengeEvent(challenge));
      Navigator.of(context).pop();
    }
  }
}

