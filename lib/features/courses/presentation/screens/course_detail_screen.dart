import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/network/api_client.dart';
import '../providers/courses_provider.dart';
import 'course_certificate_screen.dart';

/// Course Detail Screen - Full implementation
class CourseDetailScreen extends StatefulWidget {
  final int courseId;

  const CourseDetailScreen({super.key, required this.courseId});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  final ApiClient _apiClient = ApiClient();

  Map<String, dynamic>? _courseData;
  List _materials = [];
  Map<String, dynamic>? _enrollment;
  bool _isLoading = true;
  bool _isEnrolling = false;

  @override
  void initState() {
    super.initState();
    _loadCourseDetail();
  }

  Future<void> _loadCourseDetail() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiClient.get(
        '${ApiConstants.courses}/${widget.courseId}',
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text(data['error']?.toString() ?? 'Failed to load course')),
          );
        }
        setState(() => _isLoading = false);
        return;
      }
      setState(() {
        _courseData = data['course'] as Map<String, dynamic>?;
        _materials = (data['materials'] as List?) ?? [];
        _enrollment = data['enrollment'] as Map<String, dynamic>?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading course: $e')),
        );
      }
    }
  }

  Future<void> _enrollInCourse() async {
    setState(() => _isEnrolling = true);

    try {
      final success =
          await context.read<CoursesProvider>().enroll(widget.courseId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully enrolled in course!'),
            backgroundColor: AppColors.moodHappy,
          ),
        );
        await _loadCourseDetail(); // Refresh to show enrollment status
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to enroll. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isEnrolling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course Details')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (_courseData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Course Details')),
        body: const Center(
          child: Text('Failed to load course details'),
        ),
      );
    }

    final course = _courseData!;
    final teacher = course['teacher'] as Map<String, dynamic>?;
    final branch = course['branch'] as Map<String, dynamic>?;
    final isEnrolled = _enrollment != null;
    final completion = _enrollment?['completion_percentage'];
    final completionPercentage = completion is num
        ? completion.toInt()
        : int.tryParse(completion?.toString() ?? '0') ?? 0;
    final isCompleted = (_enrollment?['status']?.toString() == 'completed') ||
        completionPercentage >= 100 ||
        _enrollment?['certificate_available'] == true;
    double price;
    final p = course['price'];
    if (p is int) {
      price = p.toDouble();
    } else if (p is double) {
      price = p;
    } else if (p is String) {
      price = double.tryParse(p) ?? 0.0;
    } else {
      price = 0.0;
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _getCourseColor(course['color']?.toString()),
                      _getCourseColor(course['color']?.toString())
                          .withAlpha(178),
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    _getCourseIcon(course['icon']?.toString()),
                    size: 80,
                    color: Colors.white.withAlpha(76),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and basic info
                  Text(
                    course['name']?.toString() ?? 'Course',
                    style: AppTheme.fredokaLarge.copyWith(
                      color: AppColors.onSurface,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    course['description']?.toString() ?? '',
                    style: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Course details
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _InfoChip(
                        icon: Icons.person,
                        label: teacher?['full_name']?.toString() ?? 'Teacher',
                      ),
                      _InfoChip(
                        icon: Icons.school,
                        label: branch?['name']?.toString() ?? 'Branch',
                      ),
                      _InfoChip(
                        icon: Icons.calendar_today,
                        label: '${course['duration_weeks'] ?? 0} weeks',
                      ),
                      _InfoChip(
                        icon: Icons.people,
                        label: '${course['enrolled_count'] ?? 0} enrolled',
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Price and enroll button
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer.withAlpha(76),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Course Fee',
                              style: TextStyle(
                                color: AppColors.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              NumberFormatters.formatCurrency(
                                price,
                              ),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        if (isEnrolled)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.moodHappy,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  isCompleted
                                      ? 'Completed ($completionPercentage%)'
                                      : 'Enrolled',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (isCompleted) ...[
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CourseCertificateScreen(
                                          courseId: widget.courseId,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.workspace_premium),
                                  label: const Text('View Certificate'),
                                ),
                              ],
                            ],
                          )
                        else
                          ElevatedButton(
                            onPressed: _isEnrolling ? null : _enrollInCourse,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9999),
                              ),
                            ),
                            child: _isEnrolling
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Enroll Now',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Materials section
                  const Text(
                    'Course Materials',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_materials.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('No materials available yet'),
                      ),
                    )
                  else
                    ..._materials
                        .map((material) => _MaterialTile(material: material)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getCourseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) return AppColors.primary;
    try {
      return Color(int.parse(colorString.replaceAll('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }

  IconData _getCourseIcon(String? icon) {
    switch (icon) {
      case 'child_care':
        return Icons.child_care;
      case 'school':
        return Icons.school;
      case 'palette':
        return Icons.palette;
      case 'music_note':
        return Icons.music_note;
      case 'sports':
        return Icons.sports;
      default:
        return Icons.book;
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  final Map<String, dynamic> material;

  const _MaterialTile({required this.material});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: material['type'] == 'video'
                ? AppColors.secondaryContainer
                : AppColors.tertiaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            material['type'] == 'video'
                ? Icons.play_arrow
                : Icons.picture_as_pdf,
            color: material['type'] == 'video'
                ? AppColors.secondary
                : AppColors.tertiary,
          ),
        ),
        title: Text(material['title']?.toString() ?? 'Material'),
        subtitle: Text(
          material['description']?.toString() ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing:
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
