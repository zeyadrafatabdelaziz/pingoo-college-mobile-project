import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';

class AdminBranchesScreen extends StatefulWidget {
  const AdminBranchesScreen({super.key});

  @override
  State<AdminBranchesScreen> createState() => _AdminBranchesScreenState();
}

class _AdminBranchesScreenState extends State<AdminBranchesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _includeInactive = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<AdminProvider>().loadBranches(includeInactive: true));
    _includeInactive = true;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    await context.read<AdminProvider>().loadBranches(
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
        title: const Text('Branches Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add branch',
            onPressed: _showAddBranchDialog,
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
                      hintText: 'Search branches...',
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

                if (admin.branches.isEmpty) {
                  return const Center(
                    child: Text('No branches found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: admin.branches.length,
                    itemBuilder: (context, index) {
                      final branch = Map<String, dynamic>.from(
                        admin.branches[index] as Map,
                      );
                      return _BranchTile(
                        branch: branch,
                        onEdit: () => _showEditBranchDialog(branch),
                        onToggleDelete: () => _toggleBranchStatus(branch),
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

  Future<void> _showAddBranchDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final cityController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final openingController = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Branch'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: openingController,
                    decoration:
                        const InputDecoration(labelText: 'Opening hours'),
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
              final branch = await context.read<AdminProvider>().addBranch({
                'name': nameController.text.trim(),
                'address': addressController.text.trim(),
                'city': cityController.text.trim(),
                'phone': phoneController.text.trim(),
                'email': emailController.text.trim(),
                'opening_hours': openingController.text.trim(),
              });
              if (branch != null && dialogContext.mounted) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Branch added successfully')),
      );
    }
  }

  Future<void> _showEditBranchDialog(Map<String, dynamic> branch) async {
    final id = branch['id'] as int?;
    if (id == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController =
        TextEditingController(text: branch['name']?.toString() ?? '');
    final addressController =
        TextEditingController(text: branch['address']?.toString() ?? '');
    final cityController =
        TextEditingController(text: branch['city']?.toString() ?? '');
    final phoneController =
        TextEditingController(text: branch['phone']?.toString() ?? '');
    final emailController =
        TextEditingController(text: branch['email']?.toString() ?? '');
    final openingController =
        TextEditingController(text: branch['opening_hours']?.toString() ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Branch'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: openingController,
                    decoration:
                        const InputDecoration(labelText: 'Opening hours'),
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
              final ok = await context.read<AdminProvider>().updateBranch(id, {
                'name': nameController.text.trim(),
                'address': addressController.text.trim(),
                'city': cityController.text.trim(),
                'phone': phoneController.text.trim(),
                'email': emailController.text.trim(),
                'opening_hours': openingController.text.trim(),
              });
              if (ok && dialogContext.mounted) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Branch updated successfully')),
      );
    }
  }

  Future<void> _toggleBranchStatus(Map<String, dynamic> branch) async {
    final id = branch['id'] as int?;
    if (id == null) return;
    final isActive = branch['is_active'] != false;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isActive ? 'Delete Branch' : 'Restore Branch'),
        content: Text(
          isActive
              ? 'Are you sure you want to delete this branch?'
              : 'Do you want to restore this branch?',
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

    final ok = await context.read<AdminProvider>().toggleBranchStatus(id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? (isActive ? 'Branch deleted' : 'Branch restored')
            : 'Failed to update branch status'),
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  final Map<String, dynamic> branch;
  final VoidCallback onEdit;
  final VoidCallback onToggleDelete;

  const _BranchTile({
    required this.branch,
    required this.onEdit,
    required this.onToggleDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = branch['is_active'] != false;
    final title = branch['name']?.toString() ?? 'Branch';
    final city = branch['city']?.toString() ?? '';
    final address = branch['address']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isActive ? AppColors.primaryContainer : AppColors.outlineVariant,
          child: Icon(
            Icons.account_balance,
            color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
        title: Text(title),
        subtitle: Text('$city • $address'),
        trailing: Wrap(
          spacing: 4,
          children: [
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
