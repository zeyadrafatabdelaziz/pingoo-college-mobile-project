import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Payments Provider with comprehensive logging
class PaymentsProvider with ChangeNotifier {
  final ApiClient _apiClient;

  PaymentsProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('PaymentsProvider', 'Initialized');
  }

  List<Map<String, dynamic>> _payments = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPayments() async {
    AppLogger.flowStart('PaymentsProvider', 'Load Payments');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadPayments'});

    try {
      AppLogger.flowStep('PaymentsProvider', 'Fetching payments from API');

      final response = await _apiClient.get(ApiConstants.payments);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load payments';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('PaymentsProvider', 'Load Payments', success: false);
        return;
      }

      _payments = List<Map<String, dynamic>>.from(data['payments'] ?? []);

      AppLogger.info('PaymentsProvider', 'Loaded ${_payments.length} payments');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded',
          details: {'payments_count': _payments.length});

      notifyListeners();

      AppLogger.flowEnd('PaymentsProvider', 'Load Payments', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('PaymentsProvider', 'Failed to load payments',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('PaymentsProvider', 'Load Payments', success: false);
    }
  }

  @override
  void dispose() {
    AppLogger.debug('PaymentsProvider', 'Disposed');
    super.dispose();
  }
}
