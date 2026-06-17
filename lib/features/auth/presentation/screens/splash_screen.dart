import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// Splash Screen - App loading and initial routing with comprehensive logging
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    AppLogger.flowStart('SplashScreen', 'Initialize');
    AppLogger.info('SplashScreen', 'Splash screen displayed');
    AppLogger.userAction('SplashScreen', 'App launched');
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('onboarding_seen') ?? false;
    if (mounted && !_hasNavigated) {
      _hasNavigated = true;
      final target = hasSeenOnboarding ? '/login' : '/onboarding';
      AppLogger.navigation('SplashScreen', target);
      AppLogger.flowEnd('SplashScreen', 'Initialize', success: true);
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Pure UI only - no logic, no provider reads, no state changes
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDim],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pingoo Logo/Mascot
              Container(
                width: 320,
                height: 220,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(230),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Image.asset(
                  'assets/images/pingoo_mascot_pair.jpeg',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    AppLogger.warning(
                        'SplashScreen', 'Failed to load mascot image');
                    return const Icon(
                      Icons.palette,
                      size: 60,
                      color: AppColors.onPrimary,
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // App Name
              Text(
                AppStrings.appName,
                style: AppTheme.fredokaLarge.copyWith(
                  color: AppColors.onPrimary,
                ),
              ),

              const SizedBox(height: 8),

              // Tagline
              Text(
                AppStrings.tagline,
                style: TextStyle(
                  color: AppColors.onPrimary.withAlpha(230),
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 48),

              // Loading indicator
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.onPrimary,
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    AppLogger.debug('SplashScreen', 'Disposing');
    _hasNavigated = true;
    super.dispose();
  }
}
