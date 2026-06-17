import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/reports_provider.dart';

/// Reports Screen
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<ReportsProvider>().loadReports());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  'Daily Reports',
                  style: AppTheme.fredokaLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          Consumer<ReportsProvider>(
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
                          style: const TextStyle(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<ReportsProvider>().loadReports(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (provider.reports.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.description,
                            size: 64, color: AppColors.primary),
                        SizedBox(height: 16),
                        Text('No reports yet', style: AppTheme.fredokaMedium),
                      ],
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final report = Map<String, dynamic>.from(
                      provider.reports[index],
                    );
                    final date = DateTime.tryParse(
                      report['report_date']?.toString() ?? '',
                    );
                    final teacher = report['teacher'] as Map<String, dynamic>?;
                    final child = report['child'] as Map<String, dynamic>?;
                    final teacherName = teacher?['full_name']?.toString();
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.article, color: AppColors.primary),
                        title:
                            Text(child?['full_name']?.toString() ?? 'Report'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              date != null
                                  ? DateFormatters.formatDate(date)
                                  : 'N/A',
                            ),
                            if (teacherName != null && teacherName.isNotEmpty)
                              Text(
                                'Teacher: $teacherName',
                                style: const TextStyle(
                                    color: AppColors.onSurfaceVariant),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                  childCount: provider.reports.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
