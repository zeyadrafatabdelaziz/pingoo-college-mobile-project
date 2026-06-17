import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';

/// Admin Children Screen - Manage all children
class AdminChildrenScreen extends StatefulWidget {
  const AdminChildrenScreen({super.key});

  @override
  State<AdminChildrenScreen> createState() => _AdminChildrenScreenState();
}

class _AdminChildrenScreenState extends State<AdminChildrenScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdminProvider>().loadChildren());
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
        title: const Text('Children'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search children...',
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
                  context.read<AdminProvider>().loadChildren();
                } else {
                  context.read<AdminProvider>().loadChildren(search: query);
                }
              },
            ),
          ),

          // Children list
          Expanded(
            child: Consumer<AdminProvider>(
              builder: (context, admin, _) {
                if (admin.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (admin.children.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.child_care,
                            size: 64, color: AppColors.onSurfaceVariant),
                        SizedBox(height: 16),
                        Text('No children yet'),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<AdminProvider>().loadChildren(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: admin.children.length,
                    itemBuilder: (context, index) {
                      final child = admin.children[index];
                      return _ChildTile(child: child);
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
}

class _ChildTile extends StatelessWidget {
  final Map<String, dynamic> child;

  const _ChildTile({required this.child});

  @override
  Widget build(BuildContext context) {
    final parent = child['parent'] as Map<String, dynamic>?;
    final branch = child['branch'] as Map<String, dynamic>?;
    final gender = child['gender']?.toString() ?? '';
    final program = child['current_program']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: gender.toLowerCase() == 'male'
              ? AppColors.primaryContainer
              : AppColors.secondaryContainer,
          child: Icon(
            gender.toLowerCase() == 'male' ? Icons.boy : Icons.girl,
            color: gender.toLowerCase() == 'male'
                ? AppColors.primary
                : AppColors.secondary,
          ),
        ),
        title: Text(child['full_name']?.toString() ?? 'Child'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (parent != null)
              Text('Parent: ${parent['full_name']?.toString() ?? ''}'),
            Text(
                '$program program ${branch != null ? '• ${branch['name']?.toString() ?? ''}' : ''}'),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
