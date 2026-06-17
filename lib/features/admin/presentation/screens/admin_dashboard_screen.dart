import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/admin_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Admin Dashboard Screen - Full implementation
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdminProvider>().loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<AdminProvider>(
          builder: (context, admin, _) {
            if (admin.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (admin.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    const Text(
                      'Error loading dashboard',
                      style:
                          TextStyle(fontSize: 18, color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      admin.error!,
                      style: const TextStyle(color: AppColors.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          context.read<AdminProvider>().loadDashboard(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDim],
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Admin Dashboard',
                                style: AppTheme.fredokaLarge
                                    .copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Manage your entire system from here',
                                style: TextStyle(
                                  color: Colors.white.withAlpha(230),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              context.read<AdminProvider>().loadDashboard(),
                          icon: const Icon(
                            Icons.refresh,
                            color: Colors.white,
                          ),
                          tooltip: 'Refresh dashboard',
                        ),
                        IconButton(
                          onPressed: () => _showLogoutDialog(context),
                          icon: const Icon(
                            Icons.logout,
                            color: Colors.white,
                          ),
                          tooltip: 'Logout',
                        ),
                      ],
                    ),
                  ),
                ),

                // Stats Grid
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.5,
                      children: [
                        _StatCard(
                          icon: Icons.people,
                          label: 'Parents',
                          value: '${admin.totalParents}',
                          color: AppColors.primary,
                          onTap: () => _openRoute('/admin/parents'),
                        ),
                        _StatCard(
                          icon: Icons.school,
                          label: 'Teachers',
                          value: '${admin.totalTeachers}',
                          color: AppColors.secondary,
                          onTap: () => _openRoute('/admin/teachers'),
                        ),
                        _StatCard(
                          icon: Icons.child_care,
                          label: 'Children',
                          value: '${admin.totalChildren}',
                          color: AppColors.tertiary,
                          onTap: () => _openRoute('/admin/children'),
                        ),
                        _StatCard(
                          icon: Icons.account_balance,
                          label: 'Branches',
                          value: '${admin.totalBranches}',
                          color: AppColors.secondary,
                          onTap: () => _openRoute('/admin/branches'),
                        ),
                        _StatCard(
                          icon: Icons.book,
                          label: 'Courses',
                          value: '${admin.totalCourses}',
                          color: AppColors.primary,
                          onTap: () => _openRoute('/admin/courses'),
                        ),
                        _StatCard(
                          icon: Icons.payment,
                          label: 'Revenue',
                          value: NumberFormatters.formatCurrency(
                              admin.totalRevenue),
                          color: AppColors.moodHappy,
                          onTap: () => _openRoute('/admin/payments'),
                        ),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Control Center',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _ControlChip(
                          icon: Icons.people_alt_outlined,
                          label: 'Manage Parents',
                          onTap: () => _openRoute('/admin/parents'),
                        ),
                        _ControlChip(
                          icon: Icons.cast_for_education_outlined,
                          label: 'Manage Teachers',
                          onTap: () => _openRoute('/admin/teachers'),
                        ),
                        _ControlChip(
                          icon: Icons.child_friendly_outlined,
                          label: 'Manage Children',
                          onTap: () => _openRoute('/admin/children'),
                        ),
                        _ControlChip(
                          icon: Icons.payments_outlined,
                          label: 'Manage Payments',
                          onTap: () => _openRoute('/admin/payments'),
                        ),
                        _ControlChip(
                          icon: Icons.account_tree_outlined,
                          label: 'Branches',
                          onTap: () => _openRoute('/admin/branches'),
                        ),
                        _ControlChip(
                          icon: Icons.menu_book_outlined,
                          label: 'Courses',
                          onTap: () => _openRoute('/admin/courses'),
                        ),
                        _ControlChip(
                          icon: Icons.summarize_outlined,
                          label: 'Reports',
                          onTap: () => _openRoute('/reports'),
                        ),
                        _ControlChip(
                          icon: Icons.chat_bubble_outline,
                          label: 'Messages',
                          onTap: () => _openRoute('/messages'),
                        ),
                        _ControlChip(
                          icon: Icons.notifications_none,
                          label: 'Notifications',
                          onTap: () => _openRoute('/notifications'),
                        ),
                        _ControlChip(
                          icon: Icons.dashboard_customize_outlined,
                          label: 'Teacher View',
                          onTap: () => _openRoute('/teacher/dashboard'),
                        ),
                      ],
                    ),
                  ),
                ),

                // Quick Actions
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.person_add,
                            label: 'Add Parent',
                            color: AppColors.primary,
                            onTap: () => _showAddParentDialog(context),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickActionButton(
                            icon: Icons.person_add_alt_1,
                            label: 'Add Teacher',
                            color: AppColors.secondary,
                            onTap: () => _showAddTeacherDialog(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Recent Activity Section
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                ),

                // Recent Parents
                if (admin.recentParents.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _RecentSection(
                      title: 'New Parents',
                      items: admin.recentParents.take(3).toList(),
                      buildItem: (parent) => _RecentParentTile(parent: parent),
                      onViewAll: () => _openRoute('/admin/parents'),
                    ),
                  ),

                // Recent Enrollments
                if (admin.recentEnrollments.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _RecentSection(
                      title: 'Recent Enrollments',
                      items: admin.recentEnrollments.take(3).toList(),
                      buildItem: (enrollment) =>
                          _RecentEnrollmentTile(enrollment: enrollment),
                      onViewAll: null,
                    ),
                  ),

                // Recent Payments
                if (admin.recentPayments.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _RecentSection(
                      title: 'Recent Payments',
                      items: admin.recentPayments.take(3).toList(),
                      buildItem: (payment) =>
                          _RecentPaymentTile(payment: payment),
                      onViewAll: () => _openRoute('/admin/payments'),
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

  void _openRoute(String route) {
    context.push(route);
  }

  void _showAddParentDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController(text: 'password123');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Parent'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Enter parent\'s full name',
                  ),
                  validator: Validators.name,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'Enter email address',
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    hintText: 'Enter phone number',
                  ),
                  validator: Validators.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                  obscureText: true,
                  validator: Validators.password,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final result = await context.read<AdminProvider>().addParent({
                  'full_name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'phone': phoneController.text.trim(),
                  'password': passwordController.text.trim(),
                });
                if (result != null && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Parent added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddTeacherDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final specializationController = TextEditingController();
    final passwordController = TextEditingController(text: 'teacher123');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Teacher'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                  ),
                  validator: Validators.name,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                  validator: Validators.email,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                  ),
                  validator: Validators.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: specializationController,
                  decoration: const InputDecoration(
                    labelText: 'Specialization',
                  ),
                  validator: Validators.required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                  ),
                  obscureText: true,
                  validator: Validators.password,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final result = await context.read<AdminProvider>().addTeacher({
                  'full_name': nameController.text.trim(),
                  'email': emailController.text.trim(),
                  'phone': phoneController.text.trim(),
                  'specialization': specializationController.text.trim(),
                  'password': passwordController.text.trim(),
                });
                if (result != null && mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Teacher added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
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
}

class _ControlChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.outlineVariant.withAlpha(100)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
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
  final VoidCallback? onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: color.withAlpha(77), width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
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
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentSection extends StatelessWidget {
  final String title;
  final List items;
  final Widget Function(dynamic) buildItem;
  final VoidCallback? onViewAll;

  const _RecentSection({
    required this.title,
    required this.items,
    required this.buildItem,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              if (onViewAll != null)
                TextButton(
                  onPressed: onViewAll,
                  child: const Text('View All'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: buildItem(item),
            )),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _RecentParentTile extends StatelessWidget {
  final Map<String, dynamic> parent;

  const _RecentParentTile({required this.parent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              (parent['full_name']?.toString()[0] ?? '?').toUpperCase(),
              style: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parent['full_name']?.toString() ?? 'Parent',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  parent['email']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.moodHappy.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${parent['children_count'] ?? 0} children',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.moodHappy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentEnrollmentTile extends StatelessWidget {
  final Map<String, dynamic> enrollment;

  const _RecentEnrollmentTile({required this.enrollment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.book, color: AppColors.secondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Enrollment #${enrollment['id'] ?? '?'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.moodHappy.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              enrollment['status']?.toString().toUpperCase() ?? 'ACTIVE',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.moodHappy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentPaymentTile extends StatelessWidget {
  final Map<String, dynamic> payment;

  const _RecentPaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    final amount = payment['amount'] ?? 0;
    final status = payment['status']?.toString() ?? 'pending';
    double parsedAmount;
    if (amount is int) {
      parsedAmount = amount.toDouble();
    } else if (amount is double) {
      parsedAmount = amount;
    } else if (amount is String) {
      parsedAmount = double.tryParse(amount) ?? 0.0;
    } else {
      parsedAmount = 0.0;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                Icon(Icons.payment, color: _getStatusColor(status), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  NumberFormatters.formatCurrency(parsedAmount),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  payment['description']?.toString() ?? 'Payment',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(status).withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                color: _getStatusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.moodHappy;
      case 'pending':
        return AppColors.primary;
      case 'cancelled':
        return AppColors.error;
      case 'refunded':
        return AppColors.onSurfaceVariant;
      default:
        return AppColors.onSurfaceVariant;
    }
  }
}
