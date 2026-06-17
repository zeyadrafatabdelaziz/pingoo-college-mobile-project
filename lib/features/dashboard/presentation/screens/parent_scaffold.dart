import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/shared/widgets/bottom_nav_bar.dart';

/// Parent Scaffold - Wrapper with bottom navigation
class ParentScaffold extends StatelessWidget {
  final Widget child;

  const ParentScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    // Redirect if not a parent
    if (user != null && !user.isParent) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: AppColors.error),
              SizedBox(height: 16),
              Text('Access Denied', style: AppTheme.fredokaMedium),
              SizedBox(height: 8),
              Text('Parents only'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: const BottomNav(),
    );
  }
}
