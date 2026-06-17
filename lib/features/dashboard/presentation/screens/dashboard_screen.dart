import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../providers/dashboard_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../children/presentation/providers/children_provider.dart';

/// Dashboard Screen - Parent home

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<DashboardProvider>().loadDashboard());
    Future.microtask(() => context.read<ChildrenProvider>().loadChildren());
  }

  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course) {
    final description = course['description']?.toString() ?? '';
    final color = _getCourseColor(course['color']?.toString());
    final icon = _getCourseIcon(course['icon']?.toString());
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(14),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -2,
            bottom: -2,
            child: Icon(
              icon,
              size: 44,
              color: Colors.white.withAlpha(64),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                course['name']?.toString() ?? 'Course',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                description.isEmpty
                    ? 'Explore this class and activities.'
                    : description,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withAlpha(220),
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'Explore',
                    style: TextStyle(
                      color: Colors.white.withAlpha(238),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios,
                      size: 10, color: Colors.white.withAlpha(238)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({
    required String title,
    String? trailing,
    VoidCallback? onTrailingTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        if (trailing != null)
          TextButton(
            onPressed: onTrailingTap,
            child: Text(
              trailing,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dashboard, _) {
        final user = context.read<AuthProvider>().user;
        final parentAvatarUrl = user?.avatarUrl;
        final child = dashboard.child;
        return Scaffold(
          backgroundColor: const Color(0xFFF5F2EF),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(14),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${DateFormatters.getGreeting()}, ${_getChildFirstName(child)}! ☀️',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (child != null)
                                Text(
                                  _getChildStatusSubtitle(child),
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(225),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.go('/messages'),
                          icon: const Icon(
                            Icons.chat_bubble_outline,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.go('/notifications'),
                          icon: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _showLogoutDialog(context),
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: Colors.white,
                            backgroundImage: parentAvatarUrl != null
                                ? NetworkImage(parentAvatarUrl)
                                : null,
                            child: parentAvatarUrl == null
                                ? Icon(
                                    Icons.person,
                                    size: 16,
                                    color: AppColors.primary.withAlpha(210),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Content
                if (dashboard.isLoading)
                  const SliverFillRemaining(
                    child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                else if (dashboard.error != null)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Connection Error',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            dashboard.error!,
                            style: const TextStyle(
                                color: AppColors.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => context
                                .read<DashboardProvider>()
                                .loadDashboard(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (child == null)
                  const SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.child_care,
                            size: 64,
                            color: AppColors.primary,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No Child Added Yet',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Add your child\'s profile to get started',
                            style: TextStyle(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  // Child Status Card
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 0,
                      ),
                      child: Transform.translate(
                        offset: const Offset(0, -16),
                        child: _buildSectionContainer(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: AppColors.primaryContainer,
                                    backgroundImage:
                                        NetworkImage(_getChildPhotoUrl(child)),
                                    onBackgroundImageError: (_, __) {},
                                    child: null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          child['full_name']?.toString() ?? '',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(child)
                                                .withAlpha(24),
                                            borderRadius:
                                                BorderRadius.circular(100),
                                            border: Border.all(
                                              color: _getStatusColor(child)
                                                  .withAlpha(82),
                                            ),
                                          ),
                                          child: Text(
                                            _getCheckInStatusLabel(child),
                                            style: TextStyle(
                                              color: _getStatusColor(child),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _showChildSwitcherDialog(context),
                                    icon: const Icon(
                                      Icons.swap_horiz,
                                      size: 16,
                                      color: AppColors.primary,
                                    ),
                                    label: const Text(
                                      'Switch',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ActionButton(
                                      icon: Icons.photo_library_outlined,
                                      label: 'Today\'s Photos',
                                      onTap: () => context.go('/photos'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _ActionButton(
                                      icon: Icons.description_outlined,
                                      label: 'Daily Report',
                                      onTap: () => context.go('/reports'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 6),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(
                            title: "Today's Schedule",
                            trailing: 'View All',
                            onTrailingTap: () => context.go('/schedule'),
                          ),
                          const SizedBox(height: 10),
                          if (dashboard.schedules.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'No activities scheduled for today.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            Column(
                              children: dashboard.schedules.map((item) {
                                final schedule =
                                    Map<String, dynamic>.from(item as Map);
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          _getScheduleIcon(
                                              schedule['icon']?.toString()),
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
                                              schedule['title']?.toString() ??
                                                  '',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.onSurface,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _formatTime(schedule['start_time']
                                                  ?.toString()),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color:
                                                    AppColors.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 4),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(
                            title: 'Announcements',
                            trailing: 'View All',
                            onTrailingTap: () => context.go('/notifications'),
                          ),
                          const SizedBox(height: 8),
                          if (dashboard.notifications.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'No announcements available.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            Builder(
                              builder: (context) {
                                final notification = Map<String, dynamic>.from(
                                  dashboard.notifications.first as Map,
                                );
                                final createdAt = DateTime.tryParse(
                                  notification['created_at']?.toString() ?? '',
                                );
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.primary.withAlpha(70),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        _getNotificationIcon(notification),
                                        color: AppColors.primary,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              notification['title']
                                                      ?.toString() ??
                                                  'Announcement',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                                color: AppColors.onSurface,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              notification['message']
                                                      ?.toString() ??
                                                  '',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.onSurfaceVariant,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (createdAt != null)
                                        Text(
                                          DateFormatters.formatDateTime(
                                              createdAt),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 4),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(
                            title: 'Explore Courses',
                            trailing: 'View All',
                            onTrailingTap: () => context.go('/courses'),
                          ),
                          const SizedBox(height: 8),
                          if (dashboard.courses.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'No courses available.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            Column(
                              children: List.generate(
                                (dashboard.courses.length / 2).ceil(),
                                (rowIndex) {
                                  final leftIndex = rowIndex * 2;
                                  final rightIndex = leftIndex + 1;
                                  final leftCourse = Map<String, dynamic>.from(
                                    dashboard.courses[leftIndex]
                                        as Map<String, dynamic>,
                                  );
                                  final rightCourse =
                                      rightIndex < dashboard.courses.length
                                          ? Map<String, dynamic>.from(
                                              dashboard.courses[rightIndex]
                                                  as Map<String, dynamic>,
                                            )
                                          : null;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: _buildCourseCard(leftCourse),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: rightCourse != null
                                              ? _buildCourseCard(rightCourse)
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 14)),
                ],
              ],
            ),
          ),
        );
      },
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
                Navigator.pop(context); // Close dialog
                context.go('/login'); // Navigate to login
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChildSwitcherDialog(BuildContext context) async {
    final childrenProvider = context.read<ChildrenProvider>();
    final dashboardProvider = context.read<DashboardProvider>();

    if (childrenProvider.children.isEmpty && !childrenProvider.isLoading) {
      await childrenProvider.loadChildren();
    }

    if (!context.mounted) return;

    final children = childrenProvider.children;
    if (children.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No children found to switch.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Select Child'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: children.length,
              itemBuilder: (context, index) {
                final child = Map<String, dynamic>.from(children[index]);
                final childId = _toInt(child['id']);
                final isSelected = childId != null &&
                    childId == dashboardProvider.selectedChildId;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryContainer,
                    backgroundImage: NetworkImage(_getChildPhotoUrl(child)),
                    onBackgroundImageError: (_, __) {},
                  ),
                  title: Text(child['full_name']?.toString() ?? 'Child'),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle,
                          color: AppColors.moodHappy)
                      : null,
                  onTap: childId == null
                      ? null
                      : () async {
                          Navigator.of(dialogContext).pop();
                          dashboardProvider.setSelectedChildId(childId);
                          await dashboardProvider.loadDashboard(
                              childId: childId);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Switched to ${child['full_name'] ?? 'child'}'),
                            ),
                          );
                        },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  String _getChildPhotoUrl(Map<String, dynamic> child) {
    final photo = child['photo_url']?.toString();
    if (photo != null && photo.isNotEmpty) return photo;

    final childId = child['id']?.toString() ?? '0';
    final name = child['full_name']?.toString() ?? 'child';
    final seed = Uri.encodeComponent('child-$childId-$name');
    return 'https://api.dicebear.com/9.x/fun-emoji/png?seed=$seed&size=256';
  }

  String _getChildFirstName(Map<String, dynamic>? child) {
    if (child == null) return '';
    // Try different key access methods
    final fullName =
        child['full_name']?.toString() ?? child['fullName']?.toString() ?? '';
    if (fullName.isEmpty) return '';
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty ? parts[0] : '';
  }

  String _getChildFullName(Map<String, dynamic>? child) {
    if (child == null) return 'Your child';
    final fullName = child['full_name']?.toString() ??
        child['fullName']?.toString() ??
        'Your child';
    return fullName;
  }

  String _getChildStatusSubtitle(Map<String, dynamic> child) {
    final branch = child['branch'] as Map<String, dynamic>?;
    final branchName = branch?['name']?.toString();
    final status = _isCheckedIn(child) ? 'at school' : 'checked out';
    final branchText = branchName != null ? ' • $branchName' : '';
    return '${_getChildFullName(child)} is $status$branchText';
  }

  bool _isCheckedIn(Map<String, dynamic> child) {
    return child['check_in_status']?.toString() == 'checked_in';
  }

  String _getCheckInStatusLabel(Map<String, dynamic> child) {
    return _isCheckedIn(child) ? 'Checked In' : 'Checked Out';
  }

  Color _getStatusColor(Map<String, dynamic> child) {
    return _isCheckedIn(child) ? AppColors.moodHappy : AppColors.moodSad;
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

  IconData _getNotificationIcon(Map<String, dynamic> notification) {
    final type = notification['type']?.toString();
    switch (type) {
      case 'arrival':
        return Icons.login;
      case 'dismissal':
        return Icons.logout;
      case 'payment':
        return Icons.payment;
      case 'announcement':
        return Icons.campaign;
      case 'reminder':
        return Icons.notifications_active;
      default:
        return Icons.notifications;
    }
  }

  Color _getCourseColor(String? color) {
    if (color == null || color.isEmpty) return AppColors.primary;
    if (color.startsWith('#')) {
      try {
        return Color(int.parse(color.replaceFirst('#', '0xFF')));
      } catch (_) {
        return AppColors.primary;
      }
    }

    switch (color.toLowerCase()) {
      case 'orange':
        return AppColors.primary;
      case 'blue':
        return AppColors.secondary;
      case 'green':
        return AppColors.tertiary;
      case 'pink':
        return AppColors.scheduleRose;
      default:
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
        return Icons.auto_stories;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
