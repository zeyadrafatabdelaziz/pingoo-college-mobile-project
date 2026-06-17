import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Branches Provider with comprehensive logging
class BranchesProvider with ChangeNotifier {
  final ApiClient _apiClient;

  BranchesProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('BranchesProvider', 'Initialized');
  }

  List<Map<String, dynamic>> _branches = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get branches => _branches;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBranches() async {
    AppLogger.flowStart('BranchesProvider', 'Load Branches');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadBranches'});

    try {
      AppLogger.flowStep('BranchesProvider', 'Fetching branches from API');

      final response = await _apiClient.get(ApiConstants.branches);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load branches';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('BranchesProvider', 'Load Branches', success: false);
        return;
      }

      _branches = List<Map<String, dynamic>>.from(data['branches'] ?? []);

      AppLogger.info('BranchesProvider', 'Loaded ${_branches.length} branches');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded',
          details: {'branches_count': _branches.length});

      notifyListeners();

      AppLogger.flowEnd('BranchesProvider', 'Load Branches', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('BranchesProvider', 'Failed to load branches',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('BranchesProvider', 'Load Branches', success: false);
    }
  }

  @override
  void dispose() {
    AppLogger.debug('BranchesProvider', 'Disposed');
    super.dispose();
  }
}
