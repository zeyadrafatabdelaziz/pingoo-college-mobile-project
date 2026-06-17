import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/network/api_client.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/dashboard/presentation/providers/dashboard_provider.dart';
import 'features/courses/presentation/providers/courses_provider.dart';
import 'features/branches/presentation/providers/branches_provider.dart';
import 'features/children/presentation/providers/children_provider.dart';
import 'features/messages/presentation/providers/messages_provider.dart';
import 'features/notifications/presentation/providers/notifications_provider.dart';
import 'features/payments/presentation/providers/payments_provider.dart';
import 'features/reports/presentation/providers/reports_provider.dart';
import 'features/teacher/presentation/providers/teacher_provider.dart';
import 'features/admin/presentation/providers/admin_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const PingooCollegeApp());
}

class PingooCollegeApp extends StatefulWidget {
  const PingooCollegeApp({super.key});

  @override
  State<PingooCollegeApp> createState() => _PingooCollegeAppState();
}

class _PingooCollegeAppState extends State<PingooCollegeApp> {
  late final ApiClient _apiClient;
  late final AuthProvider _authProvider;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize API client and auth provider ONCE during app startup
    _apiClient = ApiClient();
    _authProvider =
        AuthProvider(repository: AuthRepository(apiClient: _apiClient));
    // Initialize auth asynchronously
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // This will restore the session from storage if it exists
    await _authProvider.initialize();
    // Only mark as initialized after auth is ready
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    // Clean up if needed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while auth is initializing
    if (!_isInitialized) {
      return MaterialApp(
        title: 'Pingoo College',
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          backgroundColor: AppColors.primary,
          body: Center(
            child: SizedBox(
              width: 42,
              height: 42,
              child: CircularProgressIndicator(
                color: AppColors.primaryDim,
                strokeWidth: 3,
              ),
            ),
          ),
        ),
      );
    }

    // Build the app with providers after initialization
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(
            create: (_) => DashboardProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => CoursesProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => BranchesProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => ChildrenProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => MessagesProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => NotificationsProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => PaymentsProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => ReportsProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => TeacherProvider(apiClient: _apiClient)),
        ChangeNotifierProvider(
            create: (_) => AdminProvider(apiClient: _apiClient)),
      ],
      child: MaterialApp.router(
        title: 'Pingoo College',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.createRouter(_authProvider),
      ),
    );
  }
}
