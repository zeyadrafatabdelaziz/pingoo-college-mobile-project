import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Notifications Provider with comprehensive logging
class NotificationsProvider with ChangeNotifier {
  final ApiClient _apiClient;

  NotificationsProvider({required ApiClient apiClient})
      : _apiClient = apiClient {
    AppLogger.debug('NotificationsProvider', 'Initialized');
  }

  List _notifications = [];
  bool _isLoading = false;
  String? _error;

  List get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount =>
      _notifications.where((n) => n['is_read'] != true).length;

  Future<void> loadNotifications() async {
    AppLogger.flowStart('NotificationsProvider', 'Load Notifications');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading',
        details: {'action': 'loadNotifications'});

    try {
      AppLogger.flowStep(
          'NotificationsProvider', 'Fetching notifications from API');

      final response = await _apiClient.get(ApiConstants.notifications);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load notifications';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('NotificationsProvider', 'Load Notifications',
            success: false);
        return;
      }

      _notifications = data['notifications'] ?? [];

      AppLogger.info('NotificationsProvider',
          'Loaded ${_notifications.length} notifications, $unreadCount unread');

      _isLoading = false;

      AppLogger.stateChange(this, 'Loaded', details: {
        'notifications_count': _notifications.length,
        'unread_count': unreadCount,
      });

      notifyListeners();

      AppLogger.flowEnd('NotificationsProvider', 'Load Notifications',
          success: true);
    } catch (e, stackTrace) {
      AppLogger.error('NotificationsProvider', 'Failed to load notifications',
          error: e, stackTrace: stackTrace);

      _isLoading = false;
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('NotificationsProvider', 'Load Notifications',
          success: false);
    }
  }

  Future<void> markAllRead() async {
    AppLogger.flowStart('NotificationsProvider', 'Mark All Read');
    AppLogger.userAction(
        'NotificationsProvider', 'Mark all notifications as read');

    try {
      AppLogger.flowStep(
          'NotificationsProvider', 'Sending mark-all-read request');

      final response = await _apiClient.put(
        '${ApiConstants.notifications}/read-all',
      );
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to mark notifications';
        notifyListeners();
        AppLogger.flowEnd('NotificationsProvider', 'Mark All Read',
            success: false);
        return;
      }

      final previousUnread = unreadCount;
      for (var n in _notifications) {
        n['is_read'] = true;
      }

      AppLogger.info('NotificationsProvider',
          'Marked $previousUnread notifications as read');

      AppLogger.stateChange(this, 'Updated',
          details: {'action': 'markAllRead'});

      notifyListeners();

      AppLogger.flowEnd('NotificationsProvider', 'Mark All Read',
          success: true);
    } catch (e, stackTrace) {
      AppLogger.error('NotificationsProvider', 'Failed to mark all as read',
          error: e, stackTrace: stackTrace);
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      notifyListeners();
      AppLogger.flowEnd('NotificationsProvider', 'Mark All Read',
          success: false);
    }
  }

  @override
  void dispose() {
    AppLogger.debug('NotificationsProvider', 'Disposed');
    super.dispose();
  }
}
