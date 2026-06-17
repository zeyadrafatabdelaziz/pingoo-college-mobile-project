import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../providers/teacher_provider.dart';

/// Teacher Create Report Screen - Create daily reports for students
class TeacherCreateReportScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const TeacherCreateReportScreen({
    super.key,
    required this.student,
  });

  @override
  State<TeacherCreateReportScreen> createState() =>
      _TeacherCreateReportScreenState();
}

class _TeacherCreateReportScreenState extends State<TeacherCreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String _selectedMood = 'happy';
  final Map<String, String> _meals = {
    'breakfast': '',
    'snack': '',
    'lunch': '',
  };
  String _napDuration = '90';
  final List<String> _selectedActivities = [];
  bool _isSubmitting = false;

  final List<String> _moodOptions = [
    'happy',
    'sad',
    'neutral',
    'excited',
    'tired',
  ];

  final List<String> _activityOptions = [
    'Morning Circle',
    'Art Class',
    'Story Time',
    'Outdoor Play',
    'Music Time',
    'Sensory Play',
    'Nap Time',
    'Lunch Time',
  ];

  final List<String> _napDurationOptions = [
    '0',
    '30',
    '60',
    '90',
    '120',
  ];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final reportData = {
        'child_id': widget.student['id'],
        'report_date': DateTime.now().toIso8601String().split('T')[0],
        'mood': _selectedMood,
        'meals': _meals,
        'nap_duration': int.tryParse(_napDuration) ?? 90,
        'activities': _selectedActivities,
        'notes': _notesController.text.trim(),
      };

      final result =
          await context.read<TeacherProvider>().createReport(reportData);

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Daily report created successfully!'),
            backgroundColor: AppColors.moodHappy,
          ),
        );
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daily Report - ${widget.student['full_name']}'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Student info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withAlpha(76),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      (widget.student['full_name']?.toString()[0] ?? '?')
                          .toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.student['full_name']?.toString() ?? 'Student',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          'Today: ${DateFormatters.formatDate(DateTime.now())}',
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Mood Selection
            _buildSectionHeader('How was their mood today?'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _moodOptions.map((mood) {
                final isSelected = _selectedMood == mood;
                return FilterChip(
                  selected: isSelected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_getMoodEmoji(mood)),
                      const SizedBox(width: 8),
                      Text(mood.capitalize()),
                    ],
                  ),
                  onSelected: (selected) {
                    setState(() => _selectedMood = mood);
                  },
                  selectedColor: _getMoodColor(mood).withAlpha(76),
                  checkmarkColor: _getMoodColor(mood),
                  backgroundColor: AppColors.surfaceContainer,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Meals Section
            _buildSectionHeader('Meals'),
            const SizedBox(height: 12),
            ...['breakfast', 'snack', 'lunch'].map((mealType) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mealType.capitalize(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: InputDecoration(
                        hintText: 'What did they eat for $mealType?',
                        filled: true,
                        fillColor: AppColors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      initialValue: _meals[mealType],
                      onChanged: (value) {
                        _meals[mealType] = value;
                      },
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Nap Duration
            _buildSectionHeader('Nap Duration (minutes)'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _napDurationOptions.map((duration) {
                final isSelected = _napDuration == duration;
                return ChoiceChip(
                  selected: isSelected,
                  label: Text(duration == '0' ? 'No nap' : '$duration min'),
                  onSelected: (selected) {
                    setState(() => _napDuration = duration);
                  },
                  selectedColor: AppColors.primary.withAlpha(76),
                  backgroundColor: AppColors.surfaceContainer,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Activities
            _buildSectionHeader('Activities'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _activityOptions.map((activity) {
                final isSelected = _selectedActivities.contains(activity);
                return FilterChip(
                  selected: isSelected,
                  label: Text(activity),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedActivities.add(activity);
                      } else {
                        _selectedActivities.remove(activity);
                      }
                    });
                  },
                  selectedColor: AppColors.tertiary.withAlpha(76),
                  checkmarkColor: AppColors.tertiary,
                  backgroundColor: AppColors.surfaceContainer,
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Notes
            _buildSectionHeader('Additional Notes'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Any additional observations or notes...',
                filled: true,
                fillColor: AppColors.surfaceContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please add some notes';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Report',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.onSurface,
      ),
    );
  }

  String _getMoodEmoji(String mood) {
    switch (mood) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'neutral':
        return '😐';
      case 'excited':
        return '🤩';
      case 'tired':
        return '😴';
      default:
        return '😊';
    }
  }

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'happy':
        return AppColors.moodHappy;
      case 'sad':
        return AppColors.error;
      case 'neutral':
        return AppColors.onSurfaceVariant;
      case 'excited':
        return AppColors.tertiary;
      case 'tired':
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
