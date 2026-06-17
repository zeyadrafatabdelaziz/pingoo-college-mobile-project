import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Dashboard Provider with comprehensive logging
class DashboardProvider with ChangeNotifier {
  final ApiClient _apiClient;

  DashboardProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('DashboardProvider', 'Initialized');
  }

  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _error;
  int? _selectedChildId;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedChildId => _selectedChildId;

  Map<String, dynamic>? get child => _dashboardData?['child'];
  List get schedules => _dashboardData?['schedules'] ?? [];
  List get notifications => _dashboardData?['notifications'] ?? [];
  List get courses => _dashboardData?['courses'] ?? [];

  void setSelectedChildId(int childId) {
    if (_selectedChildId == childId) return;
    _selectedChildId = childId;
    AppLogger.debug('DashboardProvider', 'Selected child set to $childId');
    notifyListeners();
  }

  Future<void> loadDashboard({int? childId}) async {
    AppLogger.flowStart('DashboardProvider', 'Load Dashboard');

    if (childId != null) {
      _selectedChildId = childId;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading',
        details: {'action': 'loadDashboard'});

    try {
      AppLogger.flowStep(
          'DashboardProvider', 'Fetching dashboard data from API');

      final response = await _apiClient.get(
        ApiConstants.dashboard,
        queryParameters:
            _selectedChildId != null ? {'child_id': _selectedChildId} : null,
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load dashboard';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('DashboardProvider', 'Load Dashboard',
            success: false);
        return;
      }

      _dashboardData = data;

      AppLogger.debug(
          'DashboardProvider',
          'Dashboard data loaded: '
              '${schedules.length} schedules, ${notifications.length} notifications, ${courses.length} courses');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded', details: {
        'schedules': schedules.length,
        'notifications': notifications.length,
        'courses': courses.length,
      });

      notifyListeners();

      AppLogger.flowEnd('DashboardProvider', 'Load Dashboard', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('DashboardProvider', 'Failed to load dashboard',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('DashboardProvider', 'Load Dashboard', success: false);
    }
  }

  @override
  void dispose() {
    AppLogger.debug('DashboardProvider', 'Disposed');
    super.dispose();
  }
}
