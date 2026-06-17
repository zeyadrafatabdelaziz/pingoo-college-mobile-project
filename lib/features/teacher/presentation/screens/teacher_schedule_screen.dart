import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/teacher_provider.dart';

class TeacherScheduleScreen extends StatefulWidget {
  const TeacherScheduleScreen({super.key});

  @override
  State<TeacherScheduleScreen> createState() => _TeacherScheduleScreenState();
}

class _TeacherScheduleScreenState extends State<TeacherScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = _normalizeWorkingDate(_selectedDate);
    final provider = context.read<TeacherProvider>();
    if (provider.dashboardData == null && !provider.isLoading) {
      Future.microtask(() => provider.loadDashboard());
    }
    Future.microtask(_refreshWeek);
  }

  Future<void> _refreshWeek() async {
    final provider = context.read<TeacherProvider>();
    final start = _startOfWeek(_selectedDate);
    await provider.loadTeacherSchedules(
      startDate: start,
      endDate: start.add(const Duration(days: 6)),
    );
  }

  DateTime _startOfWeek(DateTime date) {
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: date.weekday - 1));
  }

  bool _isSameDate(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime? _parseDateValue(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  TimeOfDay? _parseTimeOfDay(String? value) {
    if (value == null || value.isEmpty) return null;
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _timeToApi(TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  List<DateTime> _weekDays() {
    final start = _startOfWeek(_selectedDate);
    return List.generate(7, (i) => start.add(Duration(days: i)))
        .where((d) => !_isWeekend(d))
        .toList();
  }

  bool _isWeekend(DateTime date) {
    return date.weekday == DateTime.friday || date.weekday == DateTime.saturday;
  }

  DateTime _normalizeWorkingDate(DateTime date) {
    if (date.weekday == DateTime.friday) {
      return date.add(const Duration(days: 2));
    }
    if (date.weekday == DateTime.saturday) {
      return date.add(const Duration(days: 1));
    }
    return date;
  }

  String _weekdayShortLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }

  Future<void> _openScheduleEditor({Map<String, dynamic>? schedule}) async {
    final provider = context.read<TeacherProvider>();
    final studentsData = await provider.getStudents();
    if (!mounted) return;

    final students = _flattenStudents(studentsData);
    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students available for scheduling')),
      );
      return;
    }

    int? selectedChildId = schedule?['child_id'] as int?;
    selectedChildId ??= students.first['id'] as int;

    final titleController =
        TextEditingController(text: schedule?['title']?.toString() ?? '');
    final descriptionController = TextEditingController(
      text: schedule?['description']?.toString() ?? '',
    );
    final locationController = TextEditingController(
      text: schedule?['location']?.toString() ?? '',
    );

    var selectedDate = _parseDateValue(schedule?['date']) ?? _selectedDate;
    TimeOfDay? startTime =
        _parseTimeOfDay(schedule?['start_time']?.toString()) ??
            const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay? endTime = _parseTimeOfDay(schedule?['end_time']?.toString()) ??
        const TimeOfDay(hour: 10, minute: 0);

    String selectedType = schedule?['activity_type']?.toString() ?? 'activity';
    String selectedIcon = schedule?['icon']?.toString() ?? 'circle';

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: Text(schedule == null ? 'Add Activity' : 'Edit Activity'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: selectedChildId,
                          decoration:
                              const InputDecoration(labelText: 'Student'),
                          items: students
                              .map(
                                (student) => DropdownMenuItem<int>(
                                  value: student['id'] as int,
                                  child: Text(
                                      student['full_name']?.toString() ?? ''),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setLocalState(() => selectedChildId = value);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(
                              labelText: 'Activity title'),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Title is required'
                                  : null,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: descriptionController,
                          decoration:
                              const InputDecoration(labelText: 'Description'),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: locationController,
                          decoration:
                              const InputDecoration(labelText: 'Location'),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: dialogContext,
                                    initialDate:
                                        _normalizeWorkingDate(selectedDate),
                                    firstDate: DateTime.now()
                                        .subtract(const Duration(days: 365)),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                    selectableDayPredicate: (date) =>
                                        !_isWeekend(date),
                                  );
                                  if (picked != null) {
                                    setLocalState(() => selectedDate =
                                        _normalizeWorkingDate(picked));
                                  }
                                },
                                icon: const Icon(Icons.calendar_today),
                                label: Text(
                                  '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showTimePicker(
                                    context: dialogContext,
                                    initialTime: startTime ??
                                        const TimeOfDay(hour: 9, minute: 0),
                                  );
                                  if (picked != null) {
                                    setLocalState(() => startTime = picked);
                                  }
                                },
                                icon: const Icon(Icons.schedule),
                                label: Text(
                                  startTime?.format(dialogContext) ??
                                      'Start time',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showTimePicker(
                                    context: dialogContext,
                                    initialTime: endTime ??
                                        const TimeOfDay(hour: 10, minute: 0),
                                  );
                                  if (picked != null) {
                                    setLocalState(() => endTime = picked);
                                  }
                                },
                                icon: const Icon(Icons.schedule_outlined),
                                label: Text(endTime?.format(dialogContext) ??
                                    'End time'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration:
                              const InputDecoration(labelText: 'Activity type'),
                          items: const [
                            DropdownMenuItem(
                                value: 'activity', child: Text('Activity')),
                            DropdownMenuItem(
                                value: 'class', child: Text('Class')),
                            DropdownMenuItem(
                                value: 'meal', child: Text('Meal')),
                            DropdownMenuItem(value: 'nap', child: Text('Nap')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setLocalState(() => selectedType = value);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedIcon,
                          decoration: const InputDecoration(labelText: 'Icon'),
                          items: const [
                            DropdownMenuItem(
                                value: 'circle', child: Text('Default')),
                            DropdownMenuItem(
                                value: 'auto_stories', child: Text('Story')),
                            DropdownMenuItem(
                                value: 'palette', child: Text('Art')),
                            DropdownMenuItem(
                                value: 'groups', child: Text('Group')),
                            DropdownMenuItem(
                                value: 'restaurant', child: Text('Meal')),
                            DropdownMenuItem(
                                value: 'bedtime', child: Text('Nap')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setLocalState(() => selectedIcon = value);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          if (selectedChildId == null || startTime == null) {
                            return;
                          }

                          setState(() => _isSubmitting = true);

                          final payload = <String, dynamic>{
                            'child_id': selectedChildId,
                            'title': titleController.text.trim(),
                            'description': descriptionController.text.trim(),
                            'location': locationController.text.trim(),
                            'date':
                                '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                            'start_time': _timeToApi(startTime!),
                            'end_time':
                                endTime != null ? _timeToApi(endTime!) : '',
                            'activity_type': selectedType,
                            'icon': selectedIcon,
                          };

                          final ok = schedule == null
                              ? await provider.createSchedule(payload)
                              : await provider.updateSchedule(
                                  schedule['id'] as int,
                                  payload,
                                );

                          if (!mounted) return;
                          setState(() => _isSubmitting = false);

                          if (ok) {
                            Navigator.pop(dialogContext);
                            await _refreshWeek();
                            await provider.loadDashboard();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(provider.error ??
                                    'Failed to save schedule item'),
                              ),
                            );
                          }
                        },
                  child: Text(schedule == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _flattenStudents(Map<String, dynamic>? data) {
    if (data == null) return [];
    final courses = (data['courses'] as List?) ?? [];
    final result = <Map<String, dynamic>>[];
    final seen = <int>{};

    for (final courseItem in courses) {
      final item = Map<String, dynamic>.from(courseItem as Map);
      final students = (item['students'] as List?) ?? [];
      for (final studentItem in students) {
        final student = Map<String, dynamic>.from(studentItem as Map);
        final id = student['id'] as int?;
        if (id != null && !seen.contains(id)) {
          seen.add(id);
          result.add(student);
        }
      }
    }

    return result;
  }

  Future<void> _deleteSchedule(int scheduleId) async {
    final provider = context.read<TeacherProvider>();
    final ok = await provider.deleteSchedule(scheduleId);
    if (!mounted) return;

    if (ok) {
      await _refreshWeek();
      await provider.loadDashboard();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to delete activity')),
      );
    }
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/teacher/dashboard');
        break;
      case 1:
        context.go('/teacher/students');
        break;
      case 2:
        context.go('/teacher/schedule');
        break;
      case 3:
        context.go('/teacher/chat');
        break;
      case 4:
        context.go('/teacher/profile');
        break;
    }
  }

  IconData _getScheduleIcon(String? icon) {
    switch (icon) {
      case 'groups':
        return Icons.groups;
      case 'palette':
        return Icons.palette;
      case 'auto_stories':
        return Icons.auto_stories;
      case 'restaurant':
        return Icons.restaurant;
      case 'bedtime':
        return Icons.bedtime;
      default:
        return Icons.circle;
    }
  }

  String _formatTime(String? time) {
    if (time == null) return '';
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = parts[1];
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:$minute $period';
      }
    } catch (_) {}
    return time;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2EF),
      bottomNavigationBar: _TeacherBottomNavBar(
        currentIndex: 2,
        onTap: (index) => _handleBottomNavTap(context, index),
      ),
      appBar: AppBar(
        title: const Text('Schedule Manager'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _openScheduleEditor(),
            icon: const Icon(Icons.add),
            tooltip: 'Add activity',
          ),
        ],
      ),
      body: Consumer<TeacherProvider>(
        builder: (context, teacher, _) {
          final days = _weekDays();
          final dayItems = teacher.weeklySchedules.where((item) {
            final d = _parseDateValue(item['date']);
            return d != null && _isSameDate(d, _selectedDate);
          }).toList()
            ..sort((a, b) {
              final aTime = a['start_time']?.toString() ?? '';
              final bTime = b['start_time']?.toString() ?? '';
              return aTime.compareTo(bTime);
            });

          return Column(
            children: [
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final selected = _isSameDate(day, _selectedDate);
                    return InkWell(
                      onTap: () => setState(
                          () => _selectedDate = _normalizeWorkingDate(day)),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 58,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _weekdayShortLabel(day.weekday),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: days.length,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshWeek,
                  child: dayItems.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No activities for this day',
                                style: TextStyle(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: dayItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = dayItems[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.outlineVariant.withAlpha(120),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      _getScheduleIcon(
                                          item['icon']?.toString()),
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['title']?.toString() ??
                                              'Activity',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${_formatTime(item['start_time']?.toString())} - ${_formatTime(item['end_time']?.toString())}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                        Text(
                                          item['child_name']?.toString() ??
                                              'Student',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'edit') {
                                        await _openScheduleEditor(
                                            schedule: item);
                                      } else if (value == 'delete') {
                                        await _deleteSchedule(
                                            item['id'] as int);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSubmitting ? null : () => _openScheduleEditor(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
    );
  }
}

class _TeacherBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _TeacherBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surfaceContainerLowest,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.onSurfaceVariant,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.groups_outlined),
              label: 'Students',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
