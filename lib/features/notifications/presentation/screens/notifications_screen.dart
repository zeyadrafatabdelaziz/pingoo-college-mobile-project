import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/notifications_provider.dart';

/// Notifications Screen
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => context.read<NotificationsProvider>().loadNotifications());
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
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Notifications',
                        style:
                            AppTheme.fredokaLarge.copyWith(color: Colors.white),
                      ),
                    ),
                    Consumer<NotificationsProvider>(
                      builder: (context, provider, _) {
                        if (provider.unreadCount == 0) {
                          return const SizedBox.shrink();
                        }
                        return IconButton(
                          onPressed: () => provider.markAllRead(),
                          icon: const Icon(Icons.mark_email_read,
                              color: Colors.white),
                          tooltip: 'Mark all read',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Consumer<NotificationsProvider>(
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
                          onPressed: () => context
                              .read<NotificationsProvider>()
                              .loadNotifications(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (provider.notifications.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none,
                            size: 64, color: AppColors.primary),
                        SizedBox(height: 16),
                        Text('No notifications', style: AppTheme.fredokaMedium),
                      ],
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final notification = Map<String, dynamic>.from(
                      provider.notifications[index] as Map<String, dynamic>,
                    );
                    final createdAt = DateTime.tryParse(
                      notification['created_at']?.toString() ?? '',
                    );
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: ListTile(
                        leading: Icon(_getIcon(notification['icon']),
                            color: AppColors.primary),
                        title: Text(notification['title'] ?? 'Notification'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notification['message'] ?? ''),
                            if (createdAt != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                DateFormatters.formatDateTime(createdAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: provider.notifications.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String? icon) {
    switch (icon) {
      case 'announcement':
        return Icons.announcement;
      case 'payments':
        return Icons.payment;
      case 'login':
        return Icons.login;
      default:
        return Icons.notifications;
    }
  }
}
