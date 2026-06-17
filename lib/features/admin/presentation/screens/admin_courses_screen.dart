import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';

class AdminCoursesScreen extends StatefulWidget {
  const AdminCoursesScreen({super.key});

  @override
  State<AdminCoursesScreen> createState() => _AdminCoursesScreenState();
}

class _AdminCoursesScreenState extends State<AdminCoursesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _includeInactive = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final admin = context.read<AdminProvider>();
      await admin.loadTeachers();
      await admin.loadBranches(includeInactive: false);
      await admin.loadCourses(includeInactive: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() {
    return context.read<AdminProvider>().loadCourses(
          search: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
          includeInactive: _includeInactive,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses Management'),
        actions: [
          IconButton(
            onPressed: () => _showCourseDialog(),
            icon: const Icon(Icons.add),
            tooltip: 'Add course',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search courses...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.surfaceContainer,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _reload(),
                  ),
                ),
                const SizedBox(width: 12),
                FilterChip(
                  label: const Text('Show inactive'),
                  selected: _includeInactive,
                  onSelected: (value) {
                    setState(() => _includeInactive = value);
                    _reload();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer<AdminProvider>(
              builder: (context, admin, _) {
                if (admin.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (admin.courses.isEmpty) {
                  return const Center(child: Text('No courses found'));
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: admin.courses.length,
                    itemBuilder: (context, index) {
                      final course = Map<String, dynamic>.from(
                          admin.courses[index] as Map);
                      return _CourseTile(
                        course: course,
                        onEdit: () => _showCourseDialog(course: course),
                        onContent: () => _openCourseContentManager(course),
                        onToggleDelete: () => _toggleCourseStatus(course),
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

  Future<void> _showCourseDialog({Map<String, dynamic>? course}) async {
    final admin = context.read<AdminProvider>();
    final isEdit = course != null;

    final formKey = GlobalKey<FormState>();
    final nameController =
        TextEditingController(text: course?['name']?.toString() ?? '');
    final descriptionController =
        TextEditingController(text: course?['description']?.toString() ?? '');
    final categoryController =
        TextEditingController(text: course?['category']?.toString() ?? '');
    final photoController =
        TextEditingController(text: course?['photo_url']?.toString() ?? '');
    final priceController =
        TextEditingController(text: course?['price']?.toString() ?? '');
    final durationController = TextEditingController(
      text: course?['duration_weeks']?.toString() ?? '',
    );
    final ageMinController =
        TextEditingController(text: course?['age_min']?.toString() ?? '');
    final ageMaxController =
        TextEditingController(text: course?['age_max']?.toString() ?? '');
    final capacityController =
        TextEditingController(text: course?['capacity']?.toString() ?? '');

    int? selectedTeacherId = _toInt(course?['teacher_id']);
    int? selectedBranchId = _toInt(course?['branch_id']);

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Course' : 'Add Course'),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(labelText: 'Name'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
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
                        DropdownButtonFormField<int?>(
                          initialValue: selectedTeacherId,
                          decoration:
                              const InputDecoration(labelText: 'Teacher'),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ...admin.teachers.map((t) {
                              final teacher = Map<String, dynamic>.from(
                                  t as Map<dynamic, dynamic>);
                              final id = _toInt(teacher['id']);
                              return DropdownMenuItem<int?>(
                                value: id,
                                child: Text(teacher['full_name']?.toString() ??
                                    'Teacher'),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setStateDialog(() => selectedTeacherId = value);
                          },
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<int?>(
                          initialValue: selectedBranchId,
                          decoration:
                              const InputDecoration(labelText: 'Branch'),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('None'),
                            ),
                            ...admin.branches.map((b) {
                              final branch = Map<String, dynamic>.from(
                                  b as Map<dynamic, dynamic>);
                              final id = _toInt(branch['id']);
                              return DropdownMenuItem<int?>(
                                value: id,
                                child: Text(
                                    branch['name']?.toString() ?? 'Branch'),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setStateDialog(() => selectedBranchId = value);
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: categoryController,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: priceController,
                          decoration: const InputDecoration(labelText: 'Price'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: durationController,
                          decoration: const InputDecoration(
                              labelText: 'Duration (weeks)'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: ageMinController,
                                decoration:
                                    const InputDecoration(labelText: 'Age Min'),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: ageMaxController,
                                decoration:
                                    const InputDecoration(labelText: 'Age Max'),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: capacityController,
                          decoration:
                              const InputDecoration(labelText: 'Capacity'),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: photoController,
                          decoration: const InputDecoration(
                            labelText: 'Course Image URL',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final payload = <String, dynamic>{
                      'name': nameController.text.trim(),
                      'description': descriptionController.text.trim(),
                      'teacher_id': selectedTeacherId,
                      'branch_id': selectedBranchId,
                      'category': categoryController.text.trim(),
                      'price': priceController.text.trim(),
                      'duration_weeks': durationController.text.trim(),
                      'age_min': ageMinController.text.trim(),
                      'age_max': ageMaxController.text.trim(),
                      'capacity': capacityController.text.trim(),
                      'photo_url': photoController.text.trim(),
                    };

                    bool ok;
                    if (isEdit) {
                      final id = _toInt(course['id']);
                      ok = id != null
                          ? await admin.updateCourse(id, payload)
                          : false;
                    } else {
                      ok = await admin.addCourse(payload) != null;
                    }

                    if (!mounted) return;
                    if (ok) {
                      Navigator.pop(dialogContext, true);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(admin.error ?? 'Failed to save course'),
                        ),
                      );
                    }
                  },
                  child: Text(isEdit ? 'Save' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit
              ? 'Course updated successfully'
              : 'Course added successfully'),
        ),
      );
    }
  }

  Future<void> _openCourseContentManager(Map<String, dynamic> course) async {
    final admin = context.read<AdminProvider>();
    final courseId = _toInt(course['id']);
    if (courseId == null) return;

    List<Map<String, dynamic>> materials = [];

    Future<void> loadMaterials() async {
      final detail = await admin.getCourseDetail(courseId);
      materials = (detail?['materials'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [];
    }

    await loadMaterials();
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Content - ${course['name'] ?? 'Course'}'),
              content: SizedBox(
                width: 620,
                height: 420,
                child: Column(
                  children: [
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: () async {
                            final changed = await _showMaterialDialog(
                              courseId: courseId,
                            );
                            if (changed == true) {
                              await loadMaterials();
                              if (dialogContext.mounted) {
                                setStateDialog(() {});
                              }
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Content'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: materials.isEmpty
                          ? const Center(
                              child: Text('No content yet for this course'),
                            )
                          : ListView.separated(
                              itemCount: materials.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final m = materials[index];
                                final isActive = m['is_active'] != false;
                                return ListTile(
                                  tileColor: AppColors.surfaceContainer,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.primaryContainer,
                                    child: Icon(
                                      _materialIcon(m['type']?.toString()),
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  title: Text(
                                      m['title']?.toString() ?? 'Material'),
                                  subtitle: Text(
                                    '${m['type']?.toString().toUpperCase() ?? 'CONTENT'} - ${m['url'] ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Wrap(
                                    spacing: 2,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () async {
                                          final changed =
                                              await _showMaterialDialog(
                                            courseId: courseId,
                                            material: m,
                                          );
                                          if (changed == true) {
                                            await loadMaterials();
                                            if (dialogContext.mounted) {
                                              setStateDialog(() {});
                                            }
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: Icon(isActive
                                            ? Icons.delete_outline
                                            : Icons.restore),
                                        color: isActive
                                            ? AppColors.error
                                            : AppColors.primary,
                                        onPressed: () async {
                                          final ok =
                                              await admin.toggleMaterialStatus(
                                            _toInt(m['id']) ?? 0,
                                          );
                                          if (ok) {
                                            await loadMaterials();
                                            if (dialogContext.mounted) {
                                              setStateDialog(() {});
                                            }
                                          }
                                        },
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
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<bool?> _showMaterialDialog({
    required int courseId,
    Map<String, dynamic>? material,
  }) {
    final admin = context.read<AdminProvider>();
    final isEdit = material != null;

    final formKey = GlobalKey<FormState>();
    final titleController =
        TextEditingController(text: material?['title']?.toString() ?? '');
    final descriptionController = TextEditingController(
      text: material?['description']?.toString() ?? '',
    );
    final urlController =
        TextEditingController(text: material?['url']?.toString() ?? '');
    final durationController = TextEditingController(
      text: material?['duration']?.toString() ?? '',
    );
    final fileSizeController = TextEditingController(
      text: material?['file_size']?.toString() ?? '',
    );
    String selectedType = material?['type']?.toString() ?? 'video';

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(isEdit ? 'Edit Content' : 'Add Content'),
              content: SizedBox(
                width: 520,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: titleController,
                          decoration: const InputDecoration(labelText: 'Title'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(labelText: 'Type'),
                          items: const [
                            DropdownMenuItem(
                                value: 'video', child: Text('Video')),
                            DropdownMenuItem(value: 'pdf', child: Text('PDF')),
                            DropdownMenuItem(
                                value: 'image', child: Text('Image')),
                            DropdownMenuItem(
                                value: 'link', child: Text('Link')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setStateDialog(() => selectedType = v);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: urlController,
                          decoration: const InputDecoration(
                            labelText: 'Content URL (image/video/pdf/link)',
                          ),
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
                          controller: durationController,
                          decoration: const InputDecoration(
                            labelText: 'Duration in seconds (optional)',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: fileSizeController,
                          decoration: const InputDecoration(
                            labelText: 'File size (optional)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;

                    final payload = <String, dynamic>{
                      'title': titleController.text.trim(),
                      'type': selectedType,
                      'url': urlController.text.trim(),
                      'description': descriptionController.text.trim(),
                      'duration': durationController.text.trim(),
                      'file_size': fileSizeController.text.trim(),
                    };

                    bool ok;
                    if (isEdit) {
                      ok = await admin.updateCourseMaterial(
                        _toInt(material['id']) ?? 0,
                        payload,
                      );
                    } else {
                      ok = await admin.addCourseMaterial(courseId, payload) !=
                          null;
                    }

                    if (ok && dialogContext.mounted) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: Text(isEdit ? 'Save' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _toggleCourseStatus(Map<String, dynamic> course) async {
    final id = _toInt(course['id']);
    if (id == null) return;
    final isActive = course['is_active'] != false;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isActive ? 'Delete Course' : 'Restore Course'),
        content: Text(
          isActive
              ? 'Are you sure you want to delete this course?'
              : 'Do you want to restore this course?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isActive ? AppColors.error : AppColors.primary,
            ),
            child: Text(isActive ? 'Delete' : 'Restore'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final ok = await context.read<AdminProvider>().toggleCourseStatus(id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (isActive ? 'Course deleted' : 'Course restored')
            : 'Failed to update course status'),
      ),
    );
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  IconData _materialIcon(String? type) {
    switch (type) {
      case 'video':
        return Icons.play_circle_outline;
      case 'pdf':
        return Icons.picture_as_pdf_outlined;
      case 'image':
        return Icons.image_outlined;
      default:
        return Icons.link;
    }
  }
}

class _CourseTile extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onEdit;
  final VoidCallback onContent;
  final VoidCallback onToggleDelete;

  const _CourseTile({
    required this.course,
    required this.onEdit,
    required this.onContent,
    required this.onToggleDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = course['is_active'] != false;
    final teacher = course['teacher'] as Map<String, dynamic>?;
    final branch = course['branch'] as Map<String, dynamic>?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isActive ? AppColors.primaryContainer : AppColors.outlineVariant,
          child: Icon(
            Icons.menu_book,
            color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
        title: Text(course['name']?.toString() ?? 'Course'),
        subtitle: Text(
          '${teacher?['full_name'] ?? 'No teacher'} • ${branch?['name'] ?? 'No branch'}',
        ),
        trailing: Wrap(
          spacing: 0,
          children: [
            IconButton(
              tooltip: 'Manage content',
              onPressed: onContent,
              icon: const Icon(Icons.collections_bookmark_outlined),
            ),
            IconButton(
              tooltip: 'Edit',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: isActive ? 'Delete' : 'Restore',
              onPressed: onToggleDelete,
              icon: Icon(isActive ? Icons.delete_outline : Icons.restore),
              color: isActive ? AppColors.error : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
