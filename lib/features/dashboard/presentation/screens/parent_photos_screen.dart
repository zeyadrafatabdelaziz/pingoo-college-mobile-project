import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../providers/dashboard_provider.dart';

class ParentPhotosScreen extends StatefulWidget {
  const ParentPhotosScreen({super.key});

  @override
  State<ParentPhotosScreen> createState() => _ParentPhotosScreenState();
}

class _ParentPhotosScreenState extends State<ParentPhotosScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<DashboardProvider>();
    if (provider.dashboardData == null && !provider.isLoading) {
      Future.microtask(() => provider.loadDashboard());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Today\'s Photos'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboard, _) {
          if (dashboard.isLoading && dashboard.dashboardData == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final photos =
              (dashboard.dashboardData?['photos'] as List?) ?? const [];

          if (photos.isEmpty) {
            return const Center(
              child: Text(
                'No photos uploaded yet',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final item = photos[index] as Map<String, dynamic>;
              final url = item['url']?.toString() ?? '';
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: AppColors.surfaceContainer,
                  child: url.isNotEmpty
                      ? Image.network(
                          url,
                          fit: BoxFit.cover,
                        )
                      : const Icon(
                          Icons.photo,
                          color: AppColors.onSurfaceVariant,
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
