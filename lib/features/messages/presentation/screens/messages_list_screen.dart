import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/messages_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Messages List Screen
class MessagesListScreen extends StatefulWidget {
  const MessagesListScreen({super.key});

  @override
  State<MessagesListScreen> createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends State<MessagesListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MessagesProvider>().loadMessages());
  }

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthProvider>().user?.role;
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: role == 'teacher'
          ? _TeacherBottomNavBar(
              currentIndex: 3,
              onTap: (index) => _handleBottomNavTap(context, index),
            )
          : null,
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
                  'Messages',
                  style: AppTheme.fredokaLarge.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
          Consumer<MessagesProvider>(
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
                              context.read<MessagesProvider>().loadMessages(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (provider.teachers.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.message, size: 64, color: AppColors.primary),
                        SizedBox(height: 16),
                        Text('No conversations yet',
                            style: AppTheme.fredokaMedium),
                      ],
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final thread = provider.teachers[index];
                    final role = context.read<AuthProvider>().user?.role;
                    final title = thread['full_name'] ?? 'User';
                    final subtitle = role == 'teacher'
                        ? (thread['phone'] ?? 'Parent')
                        : (thread['specialization'] ?? 'Teacher');
                    final imageUrl =
                        (thread['photo_url'] ?? thread['avatar_url'])
                            ?.toString();
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage:
                              imageUrl != null ? NetworkImage(imageUrl) : null,
                          child: imageUrl == null
                              ? const Icon(Icons.person)
                              : null,
                          onBackgroundImageError: (_, __) {},
                        ),
                        title: Text(title),
                        subtitle: Text(subtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(
                          role == 'teacher'
                              ? '/teacher/chat/${thread['id']}'
                              : '/messages/${thread['id']}',
                        ),
                      ),
                    );
                  },
                  childCount: provider.teachers.length,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/teacher/dashboard');
        break;
      case 1:
        context.go('/teacher/students');
        break;
      case 2:
        context.go('/teacher/schedule');
        break;
      case 3:
        context.go('/teacher/chat');
        break;
      case 4:
        context.go('/teacher/profile');
        break;
    }
  }
}

class _TeacherBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _TeacherBottomNavBar({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.surfaceContainerLowest,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.onSurfaceVariant,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.groups_outlined),
              label: 'Students',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
