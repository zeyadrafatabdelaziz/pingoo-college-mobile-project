import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/teacher_provider.dart';
import 'teacher_students_screen.dart';
import 'teacher_create_report_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../courses/presentation/screens/course_detail_screen.dart';

/// Teacher Dashboard Screen
class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TeacherProvider>().loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F2EF),
      bottomNavigationBar: _TeacherBottomNavBar(
        currentIndex: 0,
        onTap: (index) => _handleBottomNavTap(context, index),
      ),
      body: SafeArea(
        child: Consumer<TeacherProvider>(
          builder: (context, teacher, _) {
            if (teacher.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (teacher.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    const Text(
                      'Error loading data',
                      style:
                          TextStyle(fontSize: 18, color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      teacher.error!,
                      style: const TextStyle(color: AppColors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<TeacherProvider>().loadDashboard(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final teacherInfo = teacher.teacher ?? {};
            final firstName = _getTeacherFirstName(teacherInfo);
            final subtitle = _getTeacherSubtitle(teacherInfo);
            final pendingReports =
                (teacher.dashboardData?['pending_reports'] as List?) ??
                    (teacher.dashboardData?['reports_pending'] as List?) ??
                    [];
            final myStudents =
                _extractMyStudents(teacher.dashboardData, pendingReports);
            final pendingReportsCount =
                teacher.dashboardData?['pending_reports_count'] ??
                    teacher.dashboardData?['reports_pending_count'] ??
                    pendingReports.length;
            final ratingValue = (teacher.dashboardData?['rating'] ??
                    teacher.dashboardData?['teacher']?['rating'] ??
                    4.9)
                .toString();

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(14),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(46),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Good Morning, $firstName! 👋',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      color: Colors.white.withAlpha(230),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _HeaderIconButton(
                                  icon: Icons.mail_outline,
                                  onTap: () => _showMessagesDialog(context, 0),
                                ),
                                const SizedBox(width: 8),
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Colors.white,
                                  child: Text(
                                    firstName.isNotEmpty
                                        ? firstName[0].toUpperCase()
                                        : 'T',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _HeaderIconButton(
                                  icon: Icons.logout,
                                  onTap: () => _showLogoutDialog(context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Stats Cards
                _buildSectionSliver(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          constraints.maxWidth >= 420 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.05,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider(
                                    create: (_) =>
                                        context.read<TeacherProvider>(),
                                    child: const TeacherStudentsScreen(),
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: _StatCard(
                              icon: Icons.groups,
                              label: 'Students',
                              value: '${teacher.studentsCount}',
                              color: AppColors.primary,
                            ),
                          ),
                          InkWell(
                            onTap: () =>
                                _showCoursesDialog(context, teacher.courses),
                            borderRadius: BorderRadius.circular(16),
                            child: _StatCard(
                              icon: Icons.school,
                              label: 'Courses',
                              value: '${teacher.courses.length}',
                              color: AppColors.secondary,
                            ),
                          ),
                          _StatCard(
                            icon: Icons.assignment_turned_in,
                            label: 'Reports Pending',
                            value: '$pendingReportsCount',
                            color: AppColors.scheduleAmber,
                          ),
                          _StatCard(
                            icon: Icons.star,
                            label: 'Rating',
                            value: ratingValue,
                            color: AppColors.scheduleIndigo,
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Quick Actions
                _buildSectionSliver(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          constraints.maxWidth >= 420 ? 4 : 2;
                      return GridView.count(
                        crossAxisCount: crossAxisCount,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        childAspectRatio: 1.05,
                        children: [
                          _QuickActionButton(
                            icon: Icons.edit_note,
                            label: 'Write Report',
                            color: AppColors.primary,
                            onTap: () =>
                                _selectStudentForReport(context, teacher),
                          ),
                          _QuickActionButton(
                            icon: Icons.calendar_month,
                            label: 'View Schedule',
                            color: AppColors.secondary,
                            onTap: () => _showFullScheduleDialog(
                                context, teacher.schedules, teacher),
                          ),
                          _QuickActionButton(
                            icon: Icons.chat_bubble_outline,
                            label: 'Messages',
                            color: AppColors.tertiary,
                            onTap: () => _showMessagesDialog(context, 0),
                          ),
                          _QuickActionButton(
                            icon: Icons.school,
                            label: 'My Courses',
                            color: AppColors.scheduleIndigo,
                            onTap: () =>
                                _showCoursesDialog(context, teacher.courses),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Today's Schedule
                _buildSectionSliver(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Today\'s Schedule',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () => _showFullScheduleDialog(
                                context, teacher.schedules, teacher),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (teacher.schedules.isEmpty)
                        const Text(
                          'No activities scheduled for today',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        )
                      else
                        SizedBox(
                          height: 150,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: teacher.schedules.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final schedule = Map<String, dynamic>.from(
                                teacher.schedules[index] as Map,
                              );
                              final subtitleText =
                                  _getScheduleSubtitle(schedule);
                              return InkWell(
                                onTap: () => _showScheduleDetailsDialog(
                                    context, schedule, teacher),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 140,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.outlineVariant,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Icon(
                                          _getScheduleIcon(
                                              schedule['icon']?.toString()),
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        _formatTime(
                                            schedule['start_time']?.toString()),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.onSurfaceVariant,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        schedule['title']?.toString() ?? '',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (subtitleText.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          subtitleText,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                // Pending Reports
                _buildSectionSliver(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pending Reports',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/reports'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (pendingReports.isEmpty)
                        const Text(
                          'No pending reports right now',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        )
                      else
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.outlineVariant),
                          ),
                          child: Column(
                            children: pendingReports.map((item) {
                              final report =
                                  Map<String, dynamic>.from(item as Map);
                              return _PendingReportTile(report: report);
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),

                // My Students
                _buildSectionSliver(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Students',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/teacher/students'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primary,
                            ),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (myStudents.isEmpty)
                        const Text(
                          'No students assigned yet',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount =
                                constraints.maxWidth >= 420 ? 4 : 2;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 1.08,
                              ),
                              itemCount:
                                  myStudents.length > 8 ? 8 : myStudents.length,
                              itemBuilder: (context, index) {
                                return _StudentChipCard(
                                  student: myStudents[index],
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            );
          },
        ),
      ),
    );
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

  String _getTeacherFirstName(Map<String, dynamic>? teacher) {
    final fullName = teacher?['full_name']?.toString() ?? 'Teacher';
    if (fullName.trim().isEmpty) return 'Teacher';
    return fullName.trim().split(' ')[0];
  }

  String _getTeacherSubtitle(Map<String, dynamic>? teacher) {
    final campus = teacher?['campus']?.toString() ??
        teacher?['branch']?['name']?.toString();
    final program =
        teacher?['program']?.toString() ?? teacher?['department']?.toString();
    if (campus != null && program != null) {
      return '$campus - $program';
    }
    return campus ?? program ?? 'Your classroom dashboard';
  }

  String _getScheduleSubtitle(Map<String, dynamic> schedule) {
    final childName = schedule['child_name']?.toString();
    final studentName = schedule['student']?['full_name']?.toString();
    final teacherName = schedule['teacher']?['full_name']?.toString();
    return childName ?? studentName ?? teacherName ?? '';
  }

  List<Map<String, dynamic>> _extractMyStudents(
      Map<String, dynamic>? dashboardData, List pendingReports) {
    final result = <Map<String, dynamic>>[];
    final seen = <String>{};

    final students = dashboardData?['students'];
    if (students is List) {
      for (final item in students) {
        if (item is Map) {
          final student = Map<String, dynamic>.from(item);
          final key =
              '${student['id'] ?? ''}-${student['full_name'] ?? student['name'] ?? ''}';
          if (key.trim().isNotEmpty && !seen.contains(key)) {
            seen.add(key);
            result.add(student);
          }
        }
      }
    }

    if (result.isEmpty) {
      for (final item in pendingReports) {
        if (item is Map) {
          final report = Map<String, dynamic>.from(item);
          final student = <String, dynamic>{
            'full_name': report['student_name'] ?? report['name'],
            'age': report['age'],
            'id': report['id'],
          };
          final key = '${student['id'] ?? ''}-${student['full_name'] ?? ''}';
          if ((student['full_name']?.toString().isNotEmpty ?? false) &&
              !seen.contains(key)) {
            seen.add(key);
            result.add(student);
          }
        }
      }
    }

    return result;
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

  SliverToBoxAdapter _buildSectionSliver({required Widget child}) {
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: child,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pop(context);
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showCoursesDialog(BuildContext context, List courses) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Your Courses (${courses.length})'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.school,
                      color: AppColors.secondary, size: 20),
                ),
                title: Text(course['name']?.toString() ?? ''),
                subtitle: Text('${course['enrolled_count'] ?? 0} students'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  _viewCourseDetails(context, course);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showMessagesDialog(BuildContext context, int unreadCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Messages ($unreadCount unread)'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.mail_outline, size: 64, color: AppColors.primary),
            SizedBox(height: 16),
            Text('No messages yet'),
            SizedBox(height: 8),
            Text(
              'Messages from parents will appear here',
              style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showScheduleDetailsDialog(BuildContext context,
      Map<String, dynamic> schedule, TeacherProvider teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(schedule['title']?.toString() ?? 'Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getScheduleIcon(schedule['icon']?.toString()),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Time',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.onSurfaceVariant),
                      ),
                      Text(
                        '${_formatTime(schedule['start_time']?.toString())} - ${_formatTime(schedule['end_time']?.toString())}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (schedule['description'] != null)
              Text(
                schedule['description']?.toString() ?? '',
                style: const TextStyle(color: AppColors.onSurfaceVariant),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _selectCourseForAttendance(context, teacher),
                    icon: const Icon(Icons.check_circle, size: 18),
                    label: const Text('Take Attendance'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.moodHappy,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showFullScheduleDialog(
      BuildContext context, List schedules, TeacherProvider teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Full Schedule (${schedules.length} items)'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              final schedule = schedules[index];
              return ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getScheduleIcon(schedule['icon']?.toString()),
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                title: Text(schedule['title']?.toString() ?? ''),
                subtitle: Text(
                  '${_formatTime(schedule['start_time']?.toString())} - ${_formatTime(schedule['end_time']?.toString())}',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showScheduleDetailsDialog(context, schedule, teacher);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _viewCourseDetails(BuildContext context, Map<String, dynamic> course) {
    final courseId = course['id'] as int?;
    if (courseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open course details')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => context.read<TeacherProvider>(),
          child: CourseDetailScreen(courseId: courseId),
        ),
      ),
    );
  }

  void _selectStudentForReport(BuildContext context, teacher) async {
    // Load students first
    final studentsData = await teacher.getStudents();
    if (studentsData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load students')),
      );
      return;
    }

    if (!context.mounted) return;

    // Show student selection dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Student'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: studentsData['courses'] == null ||
                  (studentsData['courses'] as List).isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.group_off,
                          size: 64, color: AppColors.onSurfaceVariant),
                      SizedBox(height: 16),
                      Text('No students found'),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: (studentsData['courses'] as List).length,
                  itemBuilder: (context, courseIndex) {
                    final courseData =
                        (studentsData['courses'] as List)[courseIndex];
                    final course = courseData['course'] as Map<String, dynamic>;
                    final students = courseData['students'] as List;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            course['name']?.toString() ?? '',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...students.map((student) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primaryContainer,
                              child: Text(
                                (student['full_name']?.toString()[0] ?? '?')
                                    .toUpperCase(),
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                                student['full_name']?.toString() ?? 'Student'),
                            subtitle: Text(
                                student['parent']?['full_name']?.toString() ??
                                    ''),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider(
                                    create: (_) =>
                                        context.read<TeacherProvider>(),
                                    child: TeacherCreateReportScreen(
                                        student: student),
                                  ),
                                ),
                              );
                            },
                          );
                        }),
                        const Divider(),
                      ],
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _selectCourseForAttendance(BuildContext context, teacher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Course for Attendance'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: teacher.courses.isEmpty
              ? const Center(
                  child: Text('No courses available'),
                )
              : ListView.builder(
                  itemCount: teacher.courses.length,
                  itemBuilder: (context, index) {
                    final course = teacher.courses[index];
                    return ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.school,
                            color: AppColors.secondary, size: 20),
                      ),
                      title: Text(course['name']?.toString() ?? ''),
                      subtitle:
                          Text('${course['enrolled_count'] ?? 0} students'),
                      onTap: () {
                        Navigator.pop(context);
                        _takeAttendance(context, course);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _takeAttendance(BuildContext context, Map<String, dynamic> course) {
    // Show attendance sheet for the course
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening attendance for ${course['name']}...'),
        action: SnackBarAction(
          label: 'OPEN',
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Attendance - ${course['name']}'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 64, color: AppColors.moodHappy),
                    const SizedBox(height: 16),
                    const Text('Attendance feature coming soon!'),
                    const SizedBox(height: 8),
                    Text(
                      'This will allow you to mark attendance for ${course['enrolled_count'] ?? 0} students',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withAlpha(120)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color.withAlpha(38),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 0.2,
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outlineVariant.withAlpha(120)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withAlpha(46),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 9,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withAlpha(40),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}

class _StudentChipCard extends StatelessWidget {
  final Map<String, dynamic> student;

  const _StudentChipCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final name = student['full_name']?.toString() ??
        student['name']?.toString() ??
        'Student';
    final age = student['age']?.toString();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant.withAlpha(120)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'S',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          if (age != null && age.isNotEmpty)
            Text(
              '$age years',
              style: const TextStyle(
                fontSize: 9,
                color: AppColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingReportTile extends StatelessWidget {
  final Map<String, dynamic> report;

  const _PendingReportTile({required this.report});

  @override
  Widget build(BuildContext context) {
    final name = report['student_name']?.toString() ??
        report['child']?['full_name']?.toString() ??
        report['name']?.toString() ??
        'Student';
    final age = report['age']?.toString();
    final level = report['level']?.toString() ??
        report['class']?.toString() ??
        report['program']?.toString();
    final subtitleParts = [
      if (age != null && age.isNotEmpty) '$age yrs',
      if (level != null && level.isNotEmpty) level,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.surfaceContainer,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'S',
              style: const TextStyle(
                color: AppColors.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                if (subtitleParts.isNotEmpty)
                  Text(
                    subtitleParts.join(' • '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.primary),
        ],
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
