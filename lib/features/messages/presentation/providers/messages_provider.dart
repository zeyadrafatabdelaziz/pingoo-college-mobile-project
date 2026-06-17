import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Messages Provider with comprehensive logging
class MessagesProvider with ChangeNotifier {
  final ApiClient _apiClient;

  MessagesProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('MessagesProvider', 'Initialized');
  }

  List<Map<String, dynamic>> _threads = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get teachers => _threads;
  List<Map<String, dynamic>> get threads => _threads;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMessages() async {
    AppLogger.flowStart('MessagesProvider', 'Load Messages');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadMessages'});

    try {
      AppLogger.flowStep('MessagesProvider', 'Fetching messages from API');

      final response = await _apiClient.get(ApiConstants.messages);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load messages';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('MessagesProvider', 'Load Messages', success: false);
        return;
      }

      final items = (data['teachers'] ?? data['parents'] ?? []) as List;
      _threads =
          items.map((item) => Map<String, dynamic>.from(item as Map)).toList();

      AppLogger.info(
          'MessagesProvider', 'Loaded ${_threads.length} message threads');

      _isLoading = false;

      AppLogger.stateChange(this, 'Loaded',
          details: {'threads_count': _threads.length});

      notifyListeners();

      AppLogger.flowEnd('MessagesProvider', 'Load Messages', success: true);
    } catch (e, stackTrace) {
      AppLogger.error('MessagesProvider', 'Failed to load messages',
          error: e, stackTrace: stackTrace);

      _isLoading = false;
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('MessagesProvider', 'Load Messages', success: false);
    }
  }

  Future<void> loadThreads() async {
    AppLogger.debug(
        'MessagesProvider', 'Loading threads (alias for loadMessages)');
    return loadMessages();
  }

  @override
  void dispose() {
    AppLogger.debug('MessagesProvider', 'Disposed');
    super.dispose();
  }
}
