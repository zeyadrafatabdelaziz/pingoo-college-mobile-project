import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Reports Provider with comprehensive logging
class ReportsProvider with ChangeNotifier {
  final ApiClient _apiClient;

  ReportsProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('ReportsProvider', 'Initialized');
  }

  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get reports => _reports;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadReports() async {
    AppLogger.flowStart('ReportsProvider', 'Load Reports');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadReports'});

    try {
      AppLogger.flowStep('ReportsProvider', 'Fetching reports from API');

      final response = await _apiClient.get(ApiConstants.reports);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load reports';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('ReportsProvider', 'Load Reports', success: false);
        return;
      }

      _reports = List<Map<String, dynamic>>.from(data['reports'] ?? []);

      AppLogger.info('ReportsProvider', 'Loaded ${_reports.length} reports');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded',
          details: {'reports_count': _reports.length});

      notifyListeners();

      AppLogger.flowEnd('ReportsProvider', 'Load Reports', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('ReportsProvider', 'Failed to load reports',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('ReportsProvider', 'Load Reports', success: false);
    }
  }

  @override
  void dispose() {
    AppLogger.debug('ReportsProvider', 'Disposed');
    super.dispose();
  }
}
