import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Children Provider with comprehensive logging
class ChildrenProvider with ChangeNotifier {
  final ApiClient _apiClient;

  ChildrenProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('ChildrenProvider', 'Initialized');
  }

  List<Map<String, dynamic>> _children = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get children => _children;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadChildren() async {
    AppLogger.flowStart('ChildrenProvider', 'Load Children');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadChildren'});

    try {
      AppLogger.flowStep('ChildrenProvider', 'Fetching children from API');

      final response = await _apiClient.get(ApiConstants.children);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load children';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('ChildrenProvider', 'Load Children', success: false);
        return;
      }

      _children = List<Map<String, dynamic>>.from(data['children'] ?? []);

      AppLogger.info('ChildrenProvider', 'Loaded ${_children.length} children');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded',
          details: {'children_count': _children.length});

      notifyListeners();

      AppLogger.flowEnd('ChildrenProvider', 'Load Children', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('ChildrenProvider', 'Failed to load children',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('ChildrenProvider', 'Load Children', success: false);
    }
  }

  /// Add a new child
  Future<Map<String, dynamic>?> addChild(Map<String, dynamic> childData) async {
    AppLogger.flowStart('ChildrenProvider', 'Add Child');

    try {
      AppLogger.flowStep('ChildrenProvider', 'Sending child data to API');

      final response = await _apiClient.post(
        ApiConstants.children,
        data: childData,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to add child';
        notifyListeners();
        AppLogger.flowEnd('ChildrenProvider', 'Add Child', success: false);
        return null;
      }

      final newChild = data['child'];

      AppLogger.info('ChildrenProvider', 'Child added successfully');

      // Refresh the list
      await loadChildren();

      AppLogger.flowEnd('ChildrenProvider', 'Add Child', success: true);

      return newChild;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('ChildrenProvider', 'Failed to add child',
          error: e, stackTrace: stackTrace);

      notifyListeners();

      AppLogger.flowEnd('ChildrenProvider', 'Add Child', success: false);

      return null;
    }
  }

  @override
  void dispose() {
    AppLogger.debug('ChildrenProvider', 'Disposed');
    super.dispose();
  }
}
