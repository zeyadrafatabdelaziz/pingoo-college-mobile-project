import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/teacher_provider.dart';
import 'teacher_create_report_screen.dart';

/// Teacher Students Screen - Shows all students grouped by courses
class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key});

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  Map<String, dynamic>? _studentsData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final data = await context.read<TeacherProvider>().getStudents();
    setState(() {
      _studentsData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: _TeacherBottomNavBar(
        currentIndex: 1,
        onTap: (index) => _handleBottomNavTap(context, index),
      ),
      appBar: AppBar(
        title: const Text('My Students'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStudents,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _studentsData == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: AppColors.error),
                      const SizedBox(height: 16),
                      const Text('Failed to load students'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _loadStudents,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _studentsData!['courses'] == null ||
                      _studentsData!['courses'].isEmpty
                  ? const Center(
                      child: Text('No students found'),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadStudents,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _studentsData!['courses'].length,
                        itemBuilder: (context, index) {
                          final course = _studentsData!['courses'][index];
                          return _CourseStudentsCard(
                            course: course,
                            onRefresh: _loadStudents,
                          );
                        },
                      ),
                    ),
    );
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

class _CourseStudentsCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onRefresh;

  const _CourseStudentsCard({
    required this.course,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final courseData = course['course'] ?? {};
    final students = course['students'] ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        courseData['name']?.toString() ?? 'Course',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Text(
                        '${students.length} student${students.length != 1 ? 's' : ''}',
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (students.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              ...students.map((student) => _StudentTile(
                    student: student,
                    onRefresh: onRefresh,
                  )),
            ] else ...[
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'No students enrolled yet',
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final Map<String, dynamic> student;
  final VoidCallback onRefresh;

  const _StudentTile({
    required this.student,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final parent = student['parent'];
    final completion = student['completion_percentage'] ?? 0;
    final parentId = parent?['id'] as int?;

    return InkWell(
      onTap: () {
        _showStudentActions(context, parentId);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primaryContainer,
              child: Text(
                (student['full_name']?.toString()[0] ?? '?').toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student['full_name']?.toString() ?? 'Student',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  if (parent != null)
                    Text(
                      'Parent: ${parent['full_name']?.toString() ?? ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getCompletionColor(completion).withAlpha(26),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                '$completion%',
                style: TextStyle(
                  color: _getCompletionColor(completion),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStudentActions(BuildContext context, int? parentId) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final studentName = student['full_name']?.toString() ?? 'Student';
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studentName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Completion: ${student['completion_percentage'] ?? 0}%',
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
                if (student['parent']?['full_name'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Parent: ${student['parent']['full_name']}',
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.assignment_outlined,
                      color: AppColors.primary),
                  title: const Text('Write Report'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider.value(
                          value: context.read<TeacherProvider>(),
                          child: TeacherCreateReportScreen(student: student),
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.chat_bubble_outline,
                      color: AppColors.primary),
                  title: const Text('Message Parent'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    if (parentId != null) {
                      context.go('/teacher/chat/$parentId');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Parent chat is not available.'),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getCompletionColor(int completion) {
    if (completion >= 80) return AppColors.moodHappy;
    if (completion >= 50) return AppColors.primary;
    return AppColors.tertiary;
  }
}
