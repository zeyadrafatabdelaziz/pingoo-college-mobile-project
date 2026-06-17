import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/app_logger.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/parent_schedule_screen.dart';
import '../../features/dashboard/presentation/screens/parent_photos_screen.dart';
import '../../features/dashboard/presentation/screens/parent_profile_screen.dart';
import '../../features/dashboard/presentation/screens/parent_scaffold.dart';
import '../../features/children/presentation/screens/children_screen.dart';
import '../../features/courses/presentation/screens/courses_list_screen.dart';
import '../../features/courses/presentation/screens/course_detail_screen.dart';
import '../../features/branches/presentation/screens/branches_screen.dart';
import '../../features/messages/presentation/screens/messages_list_screen.dart';
import '../../features/messages/presentation/screens/chat_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/payments/presentation/screens/payments_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/teacher/presentation/screens/teacher_dashboard_screen.dart';
import '../../features/teacher/presentation/screens/teacher_students_screen.dart';
import '../../features/teacher/presentation/screens/teacher_schedule_screen.dart';
import '../../features/teacher/presentation/screens/teacher_profile_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_parents_screen.dart';
import '../../features/admin/presentation/screens/admin_teachers_screen.dart';
import '../../features/admin/presentation/screens/admin_children_screen.dart';
import '../../features/admin/presentation/screens/admin_payments_screen.dart';
import '../../features/admin/presentation/screens/admin_branches_screen.dart';
import '../../features/admin/presentation/screens/admin_courses_screen.dart';

/// GoRouter configuration with auth redirects and navigation logging
class AppRouter {
  static String? _previousRoute;

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final currentRoute = state.matchedLocation;

        // Log navigation redirect
        if (_previousRoute != null && _previousRoute != currentRoute) {
          AppLogger.navigation(_previousRoute ?? 'start', currentRoute);
        }
        _previousRoute = currentRoute;

        // Splash screen handles its own navigation, don't interfere
        if (currentRoute == '/') {
          AppLogger.debug('ROUTER', 'Showing splash screen');
          return null;
        }

        final isLoggedIn = authProvider.isAuthenticated;
        final isLoginRoute =
            currentRoute == '/login' || currentRoute == '/signup';
        final isOnboardingRoute = currentRoute == '/onboarding';

        // Not logged in and not on login/signup page
        if (!isLoggedIn && !isLoginRoute && !isOnboardingRoute) {
          AppLogger.navigation('AUTH_REDIRECT', currentRoute);
          AppLogger.info('ROUTER', 'Redirecting to login (not authenticated)');
          return '/login';
        }

        if (isLoggedIn && isOnboardingRoute) {
          final user = authProvider.user;
          if (user?.role == 'teacher') {
            return '/teacher/dashboard';
          }
          if (user?.role == 'admin') {
            return '/admin/dashboard';
          }
          return '/dashboard';
        }

        // Prevent non-parent users from opening parent-only routes.
        final user = authProvider.user;
        final isParentOnlyRoute = currentRoute == '/dashboard' ||
            currentRoute == '/children' ||
            currentRoute == '/schedule' ||
            currentRoute == '/photos' ||
            currentRoute == '/courses' ||
            currentRoute.startsWith('/courses/') ||
            currentRoute == '/branches' ||
            currentRoute == '/messages' ||
            currentRoute.startsWith('/messages/') ||
            currentRoute == '/notifications' ||
            currentRoute == '/payments' ||
            currentRoute == '/reports' ||
            currentRoute == '/profile';

        if (isLoggedIn &&
            isParentOnlyRoute &&
            user != null &&
            user.role != 'parent') {
          if (user.role == 'admin') {
            return '/admin/dashboard';
          }
          if (user.role == 'teacher') {
            return '/teacher/dashboard';
          }
        }

        // Logged in and on login/signup page - redirect to dashboard
        if (isLoggedIn && isLoginRoute) {
          String targetRoute;

          if (user?.role == 'teacher') {
            targetRoute = '/teacher/dashboard';
          } else if (user?.role == 'admin') {
            targetRoute = '/admin/dashboard';
          } else {
            targetRoute = '/dashboard';
          }

          AppLogger.navigation('AUTH_REDIRECT', targetRoute);
          AppLogger.info(
              'ROUTER', 'Redirecting to $targetRoute (role: ${user?.role})');
          return targetRoute;
        }

        return null;
      },
      routes: [
        // Splash Screen
        GoRoute(
          path: '/',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building splash screen');
            return const MaterialPage(child: SplashScreen());
          },
        ),
        GoRoute(
          path: '/onboarding',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building onboarding screen');
            return const MaterialPage(child: OnboardingScreen());
          },
        ),

        // Auth Routes
        GoRoute(
          path: '/login',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building login screen');
            return const MaterialPage(child: LoginScreen());
          },
        ),
        GoRoute(
          path: '/signup',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building signup screen');
            return const MaterialPage(child: SignupScreen());
          },
        ),

        // Parent Routes (with bottom nav)
        ShellRoute(
          builder: (context, state, child) {
            AppLogger.debug(
                'ROUTER', 'Building parent scaffold with: ${state.uri}');
            return ParentScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building parent dashboard');
                return const MaterialPage(child: DashboardScreen());
              },
            ),
            GoRoute(
              path: '/children',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building children screen');
                return const MaterialPage(child: ChildrenScreen());
              },
            ),
            GoRoute(
              path: '/schedule',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building parent schedule screen');
                return const MaterialPage(child: ParentScheduleScreen());
              },
            ),
            GoRoute(
              path: '/photos',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building parent photos screen');
                return const MaterialPage(child: ParentPhotosScreen());
              },
            ),
            GoRoute(
              path: '/courses',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building courses list');
                return const MaterialPage(child: CoursesListScreen());
              },
            ),
            GoRoute(
              path: '/courses/:id',
              pageBuilder: (context, state) {
                final id = state.pathParameters['id'];
                AppLogger.debug('ROUTER', 'Building course detail: $id');
                return MaterialPage(
                    child: CourseDetailScreen(courseId: int.parse(id ?? '0')));
              },
            ),
            GoRoute(
              path: '/branches',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building branches screen');
                return const MaterialPage(child: BranchesScreen());
              },
            ),
            GoRoute(
              path: '/messages',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building messages list');
                return const MaterialPage(child: MessagesListScreen());
              },
            ),
            GoRoute(
              path: '/messages/:id',
              pageBuilder: (context, state) {
                final id = state.pathParameters['id'];
                AppLogger.debug('ROUTER', 'Building chat screen: $id');
                return MaterialPage(
                    child: ChatScreen(teacherId: int.parse(id ?? '0')));
              },
            ),
            GoRoute(
              path: '/notifications',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building notifications screen');
                return const MaterialPage(child: NotificationsScreen());
              },
            ),
            GoRoute(
              path: '/payments',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building payments screen');
                return const MaterialPage(child: PaymentsScreen());
              },
            ),
            GoRoute(
              path: '/reports',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building reports screen');
                return const MaterialPage(child: ReportsScreen());
              },
            ),
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) {
                AppLogger.debug('ROUTER', 'Building parent profile screen');
                return const MaterialPage(child: ParentProfileScreen());
              },
            ),
          ],
        ),

        // Teacher Routes
        GoRoute(
          path: '/teacher/dashboard',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building teacher dashboard');
            return const MaterialPage(child: TeacherDashboardScreen());
          },
        ),
        GoRoute(
          path: '/teacher/students',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building teacher students');
            return const MaterialPage(child: TeacherStudentsScreen());
          },
        ),
        GoRoute(
          path: '/teacher/schedule',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building teacher schedule');
            return const MaterialPage(child: TeacherScheduleScreen());
          },
        ),
        GoRoute(
          path: '/teacher/profile',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building teacher profile');
            return const MaterialPage(child: TeacherProfileScreen());
          },
        ),
        GoRoute(
          path: '/teacher/chat',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building teacher chat');
            return const MaterialPage(child: MessagesListScreen());
          },
        ),
        GoRoute(
          path: '/teacher/chat/:id',
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'];
            AppLogger.debug('ROUTER', 'Building teacher chat thread: $id');
            return MaterialPage(
              child: ChatScreen(teacherId: int.parse(id ?? '0')),
            );
          },
        ),

        // Admin Routes
        GoRoute(
          path: '/admin/dashboard',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin dashboard');
            return const MaterialPage(child: AdminDashboardScreen());
          },
        ),
        GoRoute(
          path: '/admin/parents',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin parents');
            return const MaterialPage(child: AdminParentsScreen());
          },
        ),
        GoRoute(
          path: '/admin/teachers',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin teachers');
            return const MaterialPage(child: AdminTeachersScreen());
          },
        ),
        GoRoute(
          path: '/admin/children',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin children');
            return const MaterialPage(child: AdminChildrenScreen());
          },
        ),
        GoRoute(
          path: '/admin/payments',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin payments');
            return const MaterialPage(child: AdminPaymentsScreen());
          },
        ),
        GoRoute(
          path: '/admin/branches',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin branches');
            return const MaterialPage(child: AdminBranchesScreen());
          },
        ),
        GoRoute(
          path: '/admin/courses',
          pageBuilder: (context, state) {
            AppLogger.debug('ROUTER', 'Building admin courses');
            return const MaterialPage(child: AdminCoursesScreen());
          },
        ),

        // Error Route
        GoRoute(
          path: '/error',
          pageBuilder: (context, state) {
            AppLogger.warning('ROUTER', 'Building error screen');
            return MaterialPage(
              child: Scaffold(
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: Theme.of(context).colorScheme.error),
                      const SizedBox(height: 16),
                      const Text('An error occurred'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          AppLogger.userAction('ErrorScreen', 'Go Home');
                          context.go('/');
                        },
                        child: const Text('Go Home'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
      errorBuilder: (context, state) {
        AppLogger.error('ROUTER', 'Page not found: ${state.uri}');
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline,
                    size: 64, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 16),
                Text('Page not found: ${state.uri}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    AppLogger.userAction('NotFoundScreen', 'Go Home');
                    context.go('/');
                  },
                  child: const Text('Go Home'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
