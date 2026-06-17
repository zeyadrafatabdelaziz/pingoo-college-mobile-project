import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../providers/auth_provider.dart';

/// Login Screen with comprehensive logging
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    AppLogger.flowStart('LoginScreen', 'Initialize');
    AppLogger.userAction('LoginScreen', 'Screen opened');
    _redirectIfFirstLaunch();
  }

  Future<void> _redirectIfFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('onboarding_seen') ?? false;
    if (!hasSeenOnboarding && mounted) {
      AppLogger.navigation('LoginScreen', '/onboarding');
      context.go('/onboarding');
    }
  }

  @override
  void dispose() {
    AppLogger.debug('LoginScreen', 'Disposing');
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    AppLogger.flowStart('LoginScreen', 'Login Attempt');

    if (!_formKey.currentState!.validate()) {
      AppLogger.warning('LoginScreen', 'Form validation failed');
      AppLogger.flowEnd('LoginScreen', 'Login Attempt', success: false);
      return;
    }

    AppLogger.userAction('LoginScreen', 'Login button pressed');

    final authProvider = context.read<AuthProvider>();
    authProvider.setIdentifier(_identifierController.text.trim());
    authProvider.setPassword(_passwordController.text);

    final success = await authProvider.login();

    if (success && mounted) {
      // Navigate based on role
      final role = authProvider.user?.role;

      AppLogger.info('LoginScreen',
          'Login successful, navigating to role-based dashboard');

      String targetRoute;
      if (role == 'teacher') {
        targetRoute = '/teacher/dashboard';
      } else if (role == 'admin') {
        targetRoute = '/admin/dashboard';
      } else {
        targetRoute = '/dashboard';
      }

      AppLogger.navigation('LoginScreen', targetRoute);
      context.go(targetRoute);
    } else if (mounted) {
      AppLogger.warning(
          'LoginScreen', 'Login failed: ${authProvider.errorMessage}');
    }

    AppLogger.flowEnd('LoginScreen', 'Login Attempt', success: success);
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
    AppLogger.userAction('LoginScreen', 'Toggle password visibility');
  }

  void _goToSignup() {
    AppLogger.userAction('LoginScreen', 'Navigate to Signup');
    AppLogger.navigation('LoginScreen', '/signup');
    context.go('/signup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Mascot
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width: 112,
                      height: 112,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withAlpha(45),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withAlpha(85),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/pingoo_mascot_pair.jpeg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.palette,
                            size: 50,
                            color: AppColors.primary,
                          );
                        },
                      ),
                    ),
                  ),

                  // Title
                  Text(
                    AppStrings.appName,
                    style: AppTheme.fredokaMedium.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  Text(
                    'Welcome Back! 👋',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.onSurface,
                        ),
                    textAlign: TextAlign.center,
                  ),

                  Text(
                    'Login to check on your little star',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 48),

                  // Email/Phone Field
                  TextFormField(
                    controller: _identifierController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.emailOrPhone,
                      prefixIcon: Icon(Icons.mail_outline),
                      hintText: 'Enter your contact',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email or phone';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      final authProvider = context.read<AuthProvider>();
                      authProvider.setIdentifier(value ?? '');
                    },
                  ),

                  const SizedBox(height: 16),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: AppStrings.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                      hintText: 'Enter your password',
                    ),
                    validator: Validators.password,
                    onSaved: (value) {
                      final authProvider = context.read<AuthProvider>();
                      authProvider.setPassword(value ?? '');
                    },
                  ),

                  const SizedBox(height: 32),

                  // Login Button
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      return ElevatedButton(
                        onPressed: auth.isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: AppColors.onPrimary,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(AppStrings.login),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Divider
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            color: AppColors.onSurfaceVariant,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Social Login Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            AppLogger.userAction('LoginScreen',
                                'Google login (not implemented)');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Google login will be available soon. Use email/phone for now.',
                                ),
                              ),
                            );
                          },
                          icon: Image.network(
                            'https://www.svgrepo.com/show/475656/google-color.svg',
                            width: 20,
                            height: 20,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.g_mobiledata),
                          ),
                          label: const Text('Google'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            AppLogger.userAction(
                                'LoginScreen', 'Apple login (not implemented)');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Apple login will be available soon. Use email/phone for now.',
                                ),
                              ),
                            );
                          },
                          icon: Image.network(
                            'https://www.svgrepo.com/show/511330/apple-173.svg',
                            width: 20,
                            height: 20,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.apple),
                          ),
                          label: const Text('Apple'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Signup Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        AppStrings.dontHaveAccount,
                        style: TextStyle(color: AppColors.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: _goToSignup,
                        child: const Text(AppStrings.signup),
                      ),
                    ],
                  ),

                  // Error Message
                  Consumer<AuthProvider>(
                    builder: (context, auth, _) {
                      if (auth.errorMessage != null) {
                        AppLogger.warning('LoginScreen',
                            'Showing error: ${auth.errorMessage}');

                        return Container(
                          margin: const EdgeInsets.only(top: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.error),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline,
                                  color: AppColors.error, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  auth.errorMessage!,
                                  style:
                                      const TextStyle(color: AppColors.error),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
