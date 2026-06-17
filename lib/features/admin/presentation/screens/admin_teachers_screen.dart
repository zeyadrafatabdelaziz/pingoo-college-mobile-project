import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../providers/admin_provider.dart';

/// Admin Teachers Screen - Manage all teachers
class AdminTeachersScreen extends StatefulWidget {
  const AdminTeachersScreen({super.key});

  @override
  State<AdminTeachersScreen> createState() => _AdminTeachersScreenState();
}

class _AdminTeachersScreenState extends State<AdminTeachersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdminProvider>().loadTeachers());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teachers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTeacherDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search teachers...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: AppColors.surfaceContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (query) {
                if (query.isEmpty) {
                  context.read<AdminProvider>().loadTeachers();
                } else {
                  context.read<AdminProvider>().loadTeachers(search: query);
                }
              },
            ),
          ),

          // Teachers list
          Expanded(
            child: Consumer<AdminProvider>(
              builder: (context, admin, _) {
                if (admin.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (admin.teachers.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.school,
                            size: 64, color: AppColors.onSurfaceVariant),
                        SizedBox(height: 16),
                        Text('No teachers yet'),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<AdminProvider>().loadTeachers(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: admin.teachers.length,
                    itemBuilder: (context, index) {
                      final teacher = admin.teachers[index];
                      return _TeacherTile(
                        teacher: teacher,
                        onTap: () => _openTeacherManager(teacher),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddTeacherDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final specializationController = TextEditingController();
    final passwordController = TextEditingController(text: 'teacher123');

    final result = await showDialog<bool>(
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
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: Validators.name,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  validator: Validators.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: specializationController,
                  decoration:
                      const InputDecoration(labelText: 'Specialization'),
                  validator: Validators.required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: Validators.password,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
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
                if (result != null) {
                  Navigator.pop(context, true);
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teacher added successfully!')),
      );
    }
  }

  Future<void> _openTeacherManager(Map<String, dynamic> teacher) async {
    final teacherId = teacher['id'] as int?;
    if (teacherId == null) return;

    final adminProvider = context.read<AdminProvider>();
    final detail = await adminProvider.getTeacherDetail(teacherId);
    if (!mounted) return;

    if (detail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(adminProvider.error ?? 'Failed to load teacher details')),
      );
      return;
    }

    final teacherData = Map<String, dynamic>.from(
      detail['teacher'] as Map<String, dynamic>? ?? <String, dynamic>{},
    );
    final students = (detail['students'] as List?)
            ?.map((e) => Map<String, dynamic>.from(e as Map))
            .toList() ??
        <Map<String, dynamic>>[];

    final nameController =
        TextEditingController(text: teacherData['full_name']?.toString() ?? '');
    final emailController =
        TextEditingController(text: teacherData['email']?.toString() ?? '');
    final phoneController =
        TextEditingController(text: teacherData['phone']?.toString() ?? '');
    final specializationController = TextEditingController(
      text: teacherData['specialization']?.toString() ?? '',
    );
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    bool isSubmitting = false;
    final isActive = teacherData['is_active'] != false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            final screenHeight = MediaQuery.of(context).size.height;
            final dialogHeight = screenHeight * 0.64;

            return DefaultTabController(
              length: 3,
              child: AlertDialog(
                insetPadding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                title: Text(
                  teacherData['full_name']?.toString() ?? 'Teacher',
                ),
                content: SizedBox(
                  width: 560,
                  height: dialogHeight,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Details'),
                          Tab(text: 'Students'),
                          Tab(text: 'Delete'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            Form(
                              key: formKey,
                              child: ListView(
                                padding: const EdgeInsets.only(top: 12),
                                children: [
                                  TextFormField(
                                    controller: nameController,
                                    decoration: const InputDecoration(
                                        labelText: 'Full Name'),
                                    validator: Validators.name,
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: emailController,
                                    decoration: const InputDecoration(
                                        labelText: 'Email'),
                                    validator: Validators.email,
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: phoneController,
                                    decoration: const InputDecoration(
                                        labelText: 'Phone'),
                                    validator: Validators.phone,
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: specializationController,
                                    decoration: const InputDecoration(
                                      labelText: 'Specialization',
                                    ),
                                    validator: Validators.required,
                                  ),
                                  const SizedBox(height: 10),
                                  TextFormField(
                                    controller: passwordController,
                                    obscureText: true,
                                    decoration: const InputDecoration(
                                      labelText: 'New Password (optional)',
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  FilledButton.icon(
                                    onPressed: isSubmitting
                                        ? null
                                        : () async {
                                            if (!formKey.currentState!
                                                .validate()) {
                                              return;
                                            }

                                            setLocalState(
                                                () => isSubmitting = true);
                                            final ok = await adminProvider
                                                .updateTeacher(
                                              teacherId,
                                              {
                                                'full_name':
                                                    nameController.text.trim(),
                                                'email':
                                                    emailController.text.trim(),
                                                'phone':
                                                    phoneController.text.trim(),
                                                'specialization':
                                                    specializationController
                                                        .text
                                                        .trim(),
                                                if (passwordController.text
                                                    .trim()
                                                    .isNotEmpty)
                                                  'password': passwordController
                                                      .text
                                                      .trim(),
                                              },
                                            );
                                            if (!mounted) return;
                                            setLocalState(
                                                () => isSubmitting = false);

                                            if (ok) {
                                              Navigator.pop(dialogContext);
                                              ScaffoldMessenger.of(this.context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'Teacher updated successfully'),
                                                ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(this.context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    adminProvider.error ??
                                                        'Failed to update teacher',
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                    icon: isSubmitting
                                        ? const SizedBox(
                                            height: 16,
                                            width: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.save_outlined),
                                    label: const Text('Save Changes'),
                                  ),
                                ],
                              ),
                            ),
                            students.isEmpty
                                ? const Center(
                                    child: Text('No active students enrolled'),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.only(top: 12),
                                    itemCount: students.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final student = students[index];
                                      final name =
                                          student['full_name']?.toString() ??
                                              'Student';
                                      final courseName =
                                          student['course_name']?.toString() ??
                                              'Unknown Course';
                                      final completion =
                                          student['completion_percentage'] ?? 0;

                                      return ListTile(
                                        tileColor: AppColors.surfaceContainer,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              AppColors.primaryContainer,
                                          child: Text(
                                            name.isNotEmpty
                                                ? name[0].toUpperCase()
                                                : '?',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        title: Text(name),
                                        subtitle: Text(
                                          '$courseName • $completion% complete',
                                        ),
                                      );
                                    },
                                  ),
                            ListView(
                              padding: const EdgeInsets.only(top: 16),
                              children: [
                                Icon(
                                  isActive
                                      ? Icons.person_remove_alt_1
                                      : Icons.restore,
                                  size: 46,
                                  color: isActive
                                      ? AppColors.error
                                      : AppColors.moodHappy,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  isActive
                                      ? 'Deactivate this teacher account?'
                                      : 'Restore this teacher account?',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isActive
                                      ? 'This works like delete and hides the teacher from normal activity.'
                                      : 'This will make the teacher active again.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                FilledButton.tonalIcon(
                                  onPressed: isSubmitting
                                      ? null
                                      : () async {
                                          setLocalState(
                                              () => isSubmitting = true);
                                          final ok = await adminProvider
                                              .toggleTeacherStatus(teacherId);
                                          if (!mounted) return;
                                          setLocalState(
                                              () => isSubmitting = false);

                                          if (ok) {
                                            Navigator.pop(dialogContext);
                                            ScaffoldMessenger.of(this.context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  isActive
                                                      ? 'Teacher deactivated'
                                                      : 'Teacher restored',
                                                ),
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(this.context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  adminProvider.error ??
                                                      'Failed to update status',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                  icon: Icon(
                                    isActive
                                        ? Icons.delete_outline
                                        : Icons.restore,
                                  ),
                                  label: Text(
                                    isActive
                                        ? 'Delete / Deactivate'
                                        : 'Restore Teacher',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _TeacherTile extends StatelessWidget {
  final Map<String, dynamic> teacher;
  final VoidCallback onTap;

  const _TeacherTile({required this.teacher, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final user = teacher['user'] as Map<String, dynamic>?;
    final studentsCount = teacher['students_count'] ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.secondaryContainer,
          child: Text(
            (teacher['full_name']?.toString()[0] ?? '?').toUpperCase(),
            style: const TextStyle(
                color: AppColors.secondary, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(teacher['full_name']?.toString() ?? 'Teacher'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user != null) Text(user['email']?.toString() ?? ''),
            Text(teacher['specialization']?.toString() ?? 'Teacher'),
            Text('$studentsCount student${studentsCount != 1 ? 's' : ''}'),
          ],
        ),
        trailing:
            const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
