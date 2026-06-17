import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../branches/presentation/providers/branches_provider.dart';
import '../providers/children_provider.dart';
import '../../../dashboard/presentation/providers/dashboard_provider.dart';

/// Children Screen
class ChildrenScreen extends StatefulWidget {
  const ChildrenScreen({super.key});

  @override
  State<ChildrenScreen> createState() => _ChildrenScreenState();
}

class _ChildrenScreenState extends State<ChildrenScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ChildrenProvider>().loadChildren();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddChildDialog(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDim],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: SafeArea(
                child: Text(
                  'My Children',
                  style: AppTheme.fredokaLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          Consumer<ChildrenProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary)),
                );
              }
              if (provider.error != null) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text(
                          provider.error!,
                          style: const TextStyle(
                              color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<ChildrenProvider>().loadChildren(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (provider.children.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.child_care,
                            size: 64, color: AppColors.primary),
                        SizedBox(height: 16),
                        Text(
                          'No children added yet',
                          style: AppTheme.fredokaMedium,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Tap + to add your child',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final child = Map<String, dynamic>.from(
                      provider.children[index] as Map,
                    );
                    final selectedChildId =
                        context.watch<DashboardProvider>().selectedChildId;
                    final childId = _toInt(child['id']);
                    final isSelected =
                        childId != null && childId == selectedChildId;
                    final branch = child['branch'] as Map<String, dynamic>?;
                    final branchName = branch?['name']?.toString();
                    final age = _getAge(child['date_of_birth']?.toString());
                    return Card(
                      color: isSelected
                          ? AppColors.primaryContainer.withAlpha(85)
                          : null,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          backgroundImage: child['photo_url'] != null
                              ? NetworkImage(child['photo_url'].toString())
                              : null,
                          child: child['photo_url'] == null
                              ? const Icon(Icons.child_care,
                                  color: AppColors.primary)
                              : null,
                          onBackgroundImageError: (_, __) {},
                        ),
                        title: Text(child['full_name'] ?? 'Child'),
                        subtitle: Text(
                          _buildChildSubtitle(
                            child['current_program']?.toString(),
                            branchName,
                            age,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right,
                            color: AppColors.onSurfaceVariant),
                        onTap: () async {
                          if (childId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Cannot open this child right now'),
                              ),
                            );
                            return;
                          }

                          final dashboardProvider =
                              context.read<DashboardProvider>();
                          dashboardProvider.setSelectedChildId(childId);
                          await dashboardProvider.loadDashboard(
                              childId: childId);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Showing dashboard for ${child['full_name'] ?? 'child'}',
                              ),
                            ),
                          );
                          context.go('/dashboard');
                        },
                      ),
                    );
                  },
                  childCount: provider.children.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAddChildDialog(BuildContext parentContext) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final dateController = TextEditingController();
    final genderController = TextEditingController();
    final programController = TextEditingController(text: 'nursery');
    int? selectedBranchId;

    final branchesProvider = parentContext.read<BranchesProvider>();
    if (branchesProvider.branches.isEmpty && !branchesProvider.isLoading) {
      branchesProvider.loadBranches();
    }

    showDialog(
      context: parentContext,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Child'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Child\'s Full Name',
                          hintText: 'Enter child\'s name',
                        ),
                        validator: Validators.name,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: dateController,
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth',
                          hintText: 'YYYY-MM-DD',
                        ),
                        readOnly: true,
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now()
                                .subtract(const Duration(days: 365 * 3)),
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 365 * 10)),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            dateController.text =
                                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          }
                        },
                        validator: Validators.required,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: genderController.text.isEmpty
                            ? null
                            : genderController.text,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        items: const ['male', 'female'].map((gender) {
                          return DropdownMenuItem(
                            value: gender,
                            child: Text(
                                gender[0].toUpperCase() + gender.substring(1)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            genderController.text = value;
                            setState(() {});
                          }
                        },
                        validator: (value) => value == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: programController.text,
                        decoration: const InputDecoration(labelText: 'Program'),
                        items: const ['nursery', 'academy', 'activity']
                            .map((program) {
                          return DropdownMenuItem(
                            value: program,
                            child: Text(program[0].toUpperCase() +
                                program.substring(1)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            programController.text = value;
                            setState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Consumer<BranchesProvider>(
                        builder: (context, branchesProvider, _) {
                          final branches = branchesProvider.branches;
                          if (branchesProvider.isLoading) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: LinearProgressIndicator(),
                            );
                          }
                          if (branches.isEmpty) {
                            return const SizedBox();
                          }
                          return DropdownButtonFormField<int>(
                            decoration:
                                const InputDecoration(labelText: 'Branch'),
                            initialValue: selectedBranchId,
                            items: branches.map((branch) {
                              return DropdownMenuItem<int>(
                                value: branch['id'] as int,
                                child: Text(branch['name'] ?? 'Branch'),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedBranchId = value;
                              });
                            },
                            validator: (value) =>
                                value == null ? 'Required' : null,
                          );
                        },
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
                      final childrenProvider =
                          parentContext.read<ChildrenProvider>();
                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(parentContext);

                      final result = await childrenProvider.addChild({
                        'full_name': nameController.text.trim(),
                        'date_of_birth': dateController.text.trim(),
                        'gender': genderController.text.trim(),
                        'current_program': programController.text.trim(),
                        'branch_id': selectedBranchId,
                      });
                      if (result != null && mounted) {
                        navigator.pop();
                        messenger.showSnackBar(
                          const SnackBar(
                              content: Text('Child added successfully!')),
                        );
                      }
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _buildChildSubtitle(String? program, String? branch, int? age) {
    final parts = <String>[];
    if (program != null && program.isNotEmpty) {
      parts.add(program[0].toUpperCase() + program.substring(1));
    }
    if (branch != null && branch.isNotEmpty) {
      parts.add(branch);
    }
    if (age != null) {
      parts.add('$age yrs');
    }
    return parts.isEmpty ? 'Nursery' : parts.join(' • ');
  }

  int? _getAge(String? dateOfBirth) {
    if (dateOfBirth == null || dateOfBirth.isEmpty) return null;
    final date = DateTime.tryParse(dateOfBirth);
    if (date == null) return null;
    final now = DateTime.now();
    int years = now.year - date.year;
    if (now.month < date.month ||
        (now.month == date.month && now.day < date.day)) {
      years -= 1;
    }
    return years;
  }

  int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
