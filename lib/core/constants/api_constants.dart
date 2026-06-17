class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://bnublog.pythonanywhere.com/api',
  );

  // Endpoints
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  static const String dashboard = '/dashboard';
  static const String children = '/children';
  static const String courses = '/courses';
  static const String branches = '/branches';
  static const String notifications = '/notifications';
  static const String payments = '/payments';
  static const String reports = '/reports';
  static const String schedule = '/schedule';
  static const String profile = '/profile';
  static const String profilePassword = '/profile/password';

  // Teacher endpoints
  static const String teacherDashboard = '/teacher/dashboard';
  static const String teacherStudents = '/teacher/students';
  static const String teacherReports = '/teacher/reports';
  static const String teacherSchedules = '/teacher/schedules';

  // Admin endpoints
  static const String adminDashboard = '/admin/dashboard';
  static const String adminParents = '/admin/parents';
  static const String adminTeachers = '/admin/teachers';
  static const String adminChildren = '/admin/children';
  static const String adminPayments = '/admin/payments';
  static const String adminBranches = '/admin/branches';
  static const String adminCourses = '/admin/courses';
  static const String adminMaterials = '/admin/materials';

  // Messages
  static const String messages = '/messages';

  // Timeout
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
}
