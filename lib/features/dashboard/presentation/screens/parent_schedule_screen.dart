import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/validators.dart';
import '../providers/dashboard_provider.dart';

class ParentScheduleScreen extends StatefulWidget {
  const ParentScheduleScreen({super.key});

  @override
  State<ParentScheduleScreen> createState() => _ParentScheduleScreenState();
}

class _ParentScheduleScreenState extends State<ParentScheduleScreen> {
  final ApiClient _apiClient = ApiClient();

  List<Map<String, dynamic>> _allSchedules = [];
  final Set<String> _expandedDays = <String>{};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadAllSchedules();
    });
  }

  Future<void> _loadAllSchedules() async {
    final selectedChildId = context.read<DashboardProvider>().selectedChildId;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _apiClient.get(
        ApiConstants.schedule,
        queryParameters:
            selectedChildId != null ? {'child_id': selectedChildId} : null,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        setState(() {
          _error = data['error']?.toString() ?? 'Failed to load schedules';
          _isLoading = false;
        });
        return;
      }

      final schedules = (data['schedules'] as List?) ?? [];
      _allSchedules = schedules
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();

      _allSchedules.sort((a, b) {
        final dateA = a['date']?.toString() ?? '';
        final dateB = b['date']?.toString() ?? '';
        final byDate = dateA.compareTo(dateB);
        if (byDate != 0) return byDate;

        final timeA = a['start_time']?.toString() ?? '';
        final timeB = b['start_time']?.toString() ?? '';
        return timeA.compareTo(timeB);
      });

      final groupedKeys = _groupByDay().keys.toList()..sort();
      if (groupedKeys.isNotEmpty && _expandedDays.isEmpty) {
        final todayKey = DateTime.now().toIso8601String().split('T').first;
        if (groupedKeys.contains(todayKey)) {
          _expandedDays.add(todayKey);
        } else {
          _expandedDays.add(groupedKeys.first);
        }
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e
            .toString()
            .replaceAll('ApiException: ', '')
            .replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Map<String, List<Map<String, dynamic>>> _groupByDay() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final schedule in _allSchedules) {
      final dayKey = schedule['date']?.toString() ?? 'Unknown day';
      grouped.putIfAbsent(dayKey, () => []);
      grouped[dayKey]!.add(schedule);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('All Schedule Days'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style:
                            const TextStyle(color: AppColors.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadAllSchedules,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _allSchedules.isEmpty
                  ? const Center(
                      child: Text(
                        'No activities scheduled for this child',
                        style: TextStyle(color: AppColors.onSurfaceVariant),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAllSchedules,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: _buildDayAccordionWidgets(),
                      ),
                    ),
    );
  }

  List<Widget> _buildDayAccordionWidgets() {
    final grouped = _groupByDay();
    final keys = grouped.keys.toList()..sort((a, b) => a.compareTo(b));

    final widgets = <Widget>[];
    for (final key in keys) {
      final parsedDate = DateTime.tryParse(key);
      final dayTitle =
          parsedDate != null ? DateFormatters.formatDayDate(parsedDate) : key;
      final dayItems = grouped[key] ?? [];
      final isExpanded = _expandedDays.contains(key);

      widgets.add(
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedDays.remove(key);
                    } else {
                      _expandedDays.add(key);
                    }
                  });
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dayTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          '${dayItems.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Column(
                    children: dayItems
                        .map(
                          (schedule) => Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    _getScheduleIcon(
                                        schedule['icon']?.toString()),
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        schedule['title']?.toString() ??
                                            'Activity',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_formatTime(schedule['start_time']?.toString())}${schedule['end_time'] != null ? ' - ${_formatTime(schedule['end_time']?.toString())}' : ''}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return widgets;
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
}
