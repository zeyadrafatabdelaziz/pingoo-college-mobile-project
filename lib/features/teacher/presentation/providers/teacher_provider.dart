import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Teacher Provider with comprehensive logging
class TeacherProvider with ChangeNotifier {
  final ApiClient _apiClient;

  TeacherProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('TeacherProvider', 'Initialized');
  }

  Map<String, dynamic>? _dashboardData;
  List<Map<String, dynamic>> _weeklySchedules = [];
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  List<Map<String, dynamic>> get weeklySchedules => _weeklySchedules;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Map<String, dynamic>? get teacher => _dashboardData?['teacher'];
  int get studentsCount => _dashboardData?['students_count'] ?? 0;
  List get schedules => _dashboardData?['schedules'] ?? [];
  int get unreadMessages => _dashboardData?['unread_messages'] ?? 0;
  List get courses => _dashboardData?['courses'] ?? [];

  Future<bool> loadTeacherSchedules({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    AppLogger.flowStart('TeacherProvider', 'Load Teacher Schedules');

    try {
      final start = startDate ??
          DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1));
      final end = endDate ?? start.add(const Duration(days: 6));

      final response = await _apiClient.get(
        ApiConstants.teacherSchedules,
        queryParameters: {
          'start_date': start.toIso8601String().split('T')[0],
          'end_date': end.toIso8601String().split('T')[0],
        },
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load schedules';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Load Teacher Schedules',
            success: false);
        return false;
      }

      final items = (data['schedules'] as List?) ?? [];
      _weeklySchedules =
          items.map((item) => Map<String, dynamic>.from(item as Map)).toList();
      _error = null;
      notifyListeners();

      AppLogger.info('TeacherProvider',
          'Loaded ${_weeklySchedules.length} schedule items');
      AppLogger.flowEnd('TeacherProvider', 'Load Teacher Schedules',
          success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      AppLogger.error('TeacherProvider', 'Failed to load teacher schedules',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('TeacherProvider', 'Load Teacher Schedules',
          success: false);
      return false;
    }
  }

  Future<bool> createSchedule(Map<String, dynamic> payload) async {
    AppLogger.flowStart('TeacherProvider', 'Create Schedule');
    try {
      final response = await _apiClient.post(
        ApiConstants.teacherSchedules,
        data: payload,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to create schedule';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Create Schedule', success: false);
        return false;
      }

      _error = null;
      AppLogger.flowEnd('TeacherProvider', 'Create Schedule', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      AppLogger.error('TeacherProvider', 'Failed to create schedule',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('TeacherProvider', 'Create Schedule', success: false);
      return false;
    }
  }

  Future<bool> updateSchedule(
      int scheduleId, Map<String, dynamic> payload) async {
    AppLogger.flowStart('TeacherProvider', 'Update Schedule');
    try {
      final response = await _apiClient.put(
        '${ApiConstants.teacherSchedules}/$scheduleId',
        data: payload,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to update schedule';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Update Schedule', success: false);
        return false;
      }

      _error = null;
      AppLogger.flowEnd('TeacherProvider', 'Update Schedule', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      AppLogger.error('TeacherProvider', 'Failed to update schedule',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('TeacherProvider', 'Update Schedule', success: false);
      return false;
    }
  }

  Future<bool> deleteSchedule(int scheduleId) async {
    AppLogger.flowStart('TeacherProvider', 'Delete Schedule');
    try {
      final response = await _apiClient.delete(
        '${ApiConstants.teacherSchedules}/$scheduleId',
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to delete schedule';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Delete Schedule', success: false);
        return false;
      }

      _error = null;
      AppLogger.flowEnd('TeacherProvider', 'Delete Schedule', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      AppLogger.error('TeacherProvider', 'Failed to delete schedule',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('TeacherProvider', 'Delete Schedule', success: false);
      return false;
    }
  }

  /// Load teacher dashboard data
  Future<void> loadDashboard() async {
    AppLogger.flowStart('TeacherProvider', 'Load Dashboard');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading',
        details: {'action': 'loadDashboard'});

    try {
      AppLogger.flowStep(
          'TeacherProvider', 'Fetching teacher dashboard from API');

      final response = await _apiClient.get(ApiConstants.teacherDashboard);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load dashboard';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Load Dashboard', success: false);
        return;
      }

      _dashboardData = data;

      AppLogger.info(
          'TeacherProvider',
          'Dashboard loaded: '
              '$studentsCount students, ${schedules.length} schedules, ${courses.length} courses, $unreadMessages unread messages');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded', details: {
        'students_count': studentsCount,
        'schedules_count': schedules.length,
        'courses_count': courses.length,
        'unread_messages': unreadMessages,
      });

      notifyListeners();

      AppLogger.flowEnd('TeacherProvider', 'Load Dashboard', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('TeacherProvider', 'Failed to load dashboard',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('TeacherProvider', 'Load Dashboard', success: false);
    }
  }

  /// Get teacher's students
  Future<Map<String, dynamic>?> getStudents() async {
    AppLogger.flowStart('TeacherProvider', 'Get Students');

    try {
      AppLogger.flowStep('TeacherProvider', 'Fetching students from API');

      final response = await _apiClient.get(ApiConstants.teacherStudents);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load students';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Get Students', success: false);
        return null;
      }

      AppLogger.info('TeacherProvider', 'Students data loaded');

      AppLogger.flowEnd('TeacherProvider', 'Get Students', success: true);

      return data;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('TeacherProvider', 'Failed to get students',
          error: e, stackTrace: stackTrace);

      notifyListeners();

      AppLogger.flowEnd('TeacherProvider', 'Get Students', success: false);

      return null;
    }
  }

  /// Create daily report for a student
  Future<Map<String, dynamic>?> createReport(
      Map<String, dynamic> reportData) async {
    AppLogger.flowStart('TeacherProvider', 'Create Report');

    try {
      AppLogger.flowStep('TeacherProvider', 'Sending report to API');

      final response = await _apiClient.post(
        ApiConstants.teacherReports,
        data: reportData,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to create report';
        notifyListeners();
        AppLogger.flowEnd('TeacherProvider', 'Create Report', success: false);
        return null;
      }

      AppLogger.info('TeacherProvider', 'Report created successfully');

      AppLogger.flowEnd('TeacherProvider', 'Create Report', success: true);

      return data;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('TeacherProvider', 'Failed to create report',
          error: e, stackTrace: stackTrace);

      notifyListeners();

      AppLogger.flowEnd('TeacherProvider', 'Create Report', success: false);

      return null;
    }
  }

  @override
  void dispose() {
    AppLogger.debug('TeacherProvider', 'Disposed');
    super.dispose();
  }
}
