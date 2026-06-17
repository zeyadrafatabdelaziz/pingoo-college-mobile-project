import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

/// Admin Provider - Manages all admin dashboard functionality
class AdminProvider with ChangeNotifier {
  final ApiClient _apiClient;

  AdminProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('AdminProvider', 'Initialized');
  }

  // Dashboard data
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _error;

  // List data
  List _parents = [];
  List _teachers = [];
  List _children = [];
  List _payments = [];
  List _branches = [];
  List _courses = [];

  // Getters
  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List get parents => _parents;
  List get teachers => _teachers;
  List get children => _children;
  List get payments => _payments;
  List get branches => _branches;
  List get courses => _courses;

  // Dashboard stats getters
  Map<String, dynamic>? get stats => _dashboardData?['stats'];
  List get recentParents => _dashboardData?['recent_parents'] ?? [];
  List get recentEnrollments => _dashboardData?['recent_enrollments'] ?? [];
  List get recentPayments => _dashboardData?['recent_payments'] ?? [];

  int get totalParents => stats?['parents'] ?? 0;
  int get totalTeachers => stats?['teachers'] ?? 0;
  int get totalChildren => stats?['children'] ?? 0;
  int get totalBranches => stats?['branches'] ?? 0;
  int get totalCourses => stats?['courses'] ?? 0;
  int get totalEnrollments => stats?['enrollments'] ?? 0;
  double get totalRevenue {
    final value = stats?['revenue'];
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Load admin dashboard data
  Future<void> loadDashboard() async {
    AppLogger.flowStart('AdminProvider', 'Load Dashboard');

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      AppLogger.flowStep('AdminProvider', 'Fetching admin dashboard from API');
      final response = await _apiClient.get('/admin/dashboard');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load dashboard';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Dashboard', success: false);
        return;
      }

      _dashboardData = data;

      AppLogger.info(
          'AdminProvider',
          'Dashboard loaded: '
              '$totalParents parents, $totalTeachers teachers, $totalChildren children, EGP ${totalRevenue.toStringAsFixed(0)} revenue');

      _isLoading = false;
      notifyListeners();

      AppLogger.flowEnd('AdminProvider', 'Load Dashboard', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');
      AppLogger.error('AdminProvider', 'Failed to load dashboard',
          error: e, stackTrace: stackTrace);
      _isLoading = false;
      notifyListeners();
      AppLogger.flowEnd('AdminProvider', 'Load Dashboard', success: false);
    }
  }

  /// Load all parents
  Future<void> loadParents({String? search}) async {
    AppLogger.flowStart('AdminProvider', 'Load Parents');

    try {
      final queryParams = search != null ? {'search': search} : null;
      final response =
          await _apiClient.get('/admin/parents', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load parents';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Parents', success: false);
        return;
      }

      _parents = data['parents'] ?? [];

      AppLogger.info('AdminProvider', 'Loaded ${_parents.length} parents');
      notifyListeners();

      AppLogger.flowEnd('AdminProvider', 'Load Parents', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load parents',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Load Parents', success: false);
      notifyListeners();
    }
  }

  /// Load all teachers
  Future<void> loadTeachers({String? search}) async {
    AppLogger.flowStart('AdminProvider', 'Load Teachers');

    try {
      final queryParams = search != null ? {'search': search} : null;
      final response =
          await _apiClient.get('/admin/teachers', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load teachers';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Teachers', success: false);
        return;
      }

      _teachers = data['teachers'] ?? [];

      AppLogger.info('AdminProvider', 'Loaded ${_teachers.length} teachers');
      notifyListeners();

      AppLogger.flowEnd('AdminProvider', 'Load Teachers', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load teachers',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Load Teachers', success: false);
      notifyListeners();
    }
  }

  /// Load all children
  Future<void> loadChildren({String? search, int? branchId}) async {
    AppLogger.flowStart('AdminProvider', 'Load Children');

    try {
      final queryParams = <String, dynamic>{};
      if (search != null) queryParams['search'] = search;
      if (branchId != null) queryParams['branch_id'] = branchId.toString();

      final response =
          await _apiClient.get('/admin/children', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load children';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Children', success: false);
        return;
      }

      _children = data['children'] ?? [];

      AppLogger.info('AdminProvider', 'Loaded ${_children.length} children');
      notifyListeners();

      AppLogger.flowEnd('AdminProvider', 'Load Children', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load children',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Load Children', success: false);
      notifyListeners();
    }
  }

  /// Load all payments
  Future<void> loadPayments({String? status}) async {
    AppLogger.flowStart('AdminProvider', 'Load Payments');

    try {
      final queryParams = status != null ? {'status': status} : null;
      final response =
          await _apiClient.get('/admin/payments', queryParameters: queryParams);
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load payments';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Payments', success: false);
        return;
      }

      _payments = data['payments'] ?? [];

      AppLogger.info('AdminProvider', 'Loaded ${_payments.length} payments');
      notifyListeners();

      AppLogger.flowEnd('AdminProvider', 'Load Payments', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load payments',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Load Payments', success: false);
      notifyListeners();
    }
  }

  /// Add new parent
  Future<Map<String, dynamic>?> addParent(
      Map<String, dynamic> parentData) async {
    AppLogger.flowStart('AdminProvider', 'Add Parent');

    try {
      final response =
          await _apiClient.post('/admin/parents', data: parentData);
      AppLogger.info('AdminProvider', 'Parent added successfully');
      await loadParents(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Add Parent', success: true);
      return response.data['parent'];
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to add parent',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Add Parent', success: false);
      return null;
    }
  }

  /// Add new teacher
  Future<Map<String, dynamic>?> addTeacher(
      Map<String, dynamic> teacherData) async {
    AppLogger.flowStart('AdminProvider', 'Add Teacher');

    try {
      final response =
          await _apiClient.post('/admin/teachers', data: teacherData);
      AppLogger.info('AdminProvider', 'Teacher added successfully');
      await loadTeachers(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Add Teacher', success: true);
      return response.data['teacher'];
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to add teacher',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Add Teacher', success: false);
      return null;
    }
  }

  /// Get teacher detail including active students
  Future<Map<String, dynamic>?> getTeacherDetail(int id) async {
    AppLogger.flowStart('AdminProvider', 'Get Teacher Detail');

    try {
      final response = await _apiClient.get('/admin/teachers/$id');
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load teacher details';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Get Teacher Detail',
            success: false);
        return null;
      }

      _error = null;
      AppLogger.flowEnd('AdminProvider', 'Get Teacher Detail', success: true);
      return data;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to get teacher detail',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Get Teacher Detail', success: false);
      notifyListeners();
      return null;
    }
  }

  /// Update teacher profile
  Future<bool> updateTeacher(int id, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Update Teacher');

    try {
      await _apiClient.put('/admin/teachers/$id', data: data);
      AppLogger.info('AdminProvider', 'Teacher updated successfully');
      await loadTeachers(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Update Teacher', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update teacher',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Teacher', success: false);
      return false;
    }
  }

  /// Toggle teacher active status (soft delete/restore)
  Future<bool> toggleTeacherStatus(int id) async {
    AppLogger.flowStart('AdminProvider', 'Toggle Teacher Status');

    try {
      await _apiClient.delete('/admin/teachers/$id');
      AppLogger.info('AdminProvider', 'Teacher status toggled');
      await loadTeachers(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Toggle Teacher Status',
          success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to toggle teacher status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Toggle Teacher Status',
          success: false);
      return false;
    }
  }

  /// Update parent
  Future<bool> updateParent(int id, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Update Parent');

    try {
      await _apiClient.put('/admin/parents/$id', data: data);
      AppLogger.info('AdminProvider', 'Parent updated successfully');
      await loadParents(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Update Parent', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update parent',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Parent', success: false);
      return false;
    }
  }

  /// Toggle parent active status
  Future<bool> toggleParentStatus(int id) async {
    AppLogger.flowStart('AdminProvider', 'Toggle Parent Status');

    try {
      await _apiClient.delete('/admin/parents/$id');
      AppLogger.info('AdminProvider', 'Parent status toggled');
      await loadParents(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Toggle Parent Status', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to toggle parent status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Toggle Parent Status',
          success: false);
      return false;
    }
  }

  /// Update payment status
  Future<bool> updatePaymentStatus(int id, String status) async {
    AppLogger.flowStart('AdminProvider', 'Update Payment Status');

    try {
      await _apiClient.put('/admin/payments/$id', data: {'status': status});
      AppLogger.info('AdminProvider', 'Payment status updated to $status');
      await loadPayments(); // Refresh list
      AppLogger.flowEnd('AdminProvider', 'Update Payment Status',
          success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update payment status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Payment Status',
          success: false);
      return false;
    }
  }

  /// Load all branches (admin)
  Future<void> loadBranches(
      {String? search, bool includeInactive = false}) async {
    AppLogger.flowStart('AdminProvider', 'Load Branches');

    try {
      final queryParams = <String, dynamic>{
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (includeInactive) 'include_inactive': '1',
      };

      final response = await _apiClient.get(
        ApiConstants.adminBranches,
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load branches';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Branches', success: false);
        return;
      }

      _branches = data['branches'] ?? [];
      _error = null;
      AppLogger.info('AdminProvider', 'Loaded ${_branches.length} branches');
      notifyListeners();
      AppLogger.flowEnd('AdminProvider', 'Load Branches', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load branches',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Load Branches', success: false);
      notifyListeners();
    }
  }

  /// Add branch
  Future<Map<String, dynamic>?> addBranch(Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Add Branch');

    try {
      final response =
          await _apiClient.post(ApiConstants.adminBranches, data: data);
      await loadBranches();
      AppLogger.flowEnd('AdminProvider', 'Add Branch', success: true);
      return response.data['branch'];
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to add branch',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Add Branch', success: false);
      return null;
    }
  }

  /// Update branch
  Future<bool> updateBranch(int id, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Update Branch');

    try {
      await _apiClient.put('${ApiConstants.adminBranches}/$id', data: data);
      await loadBranches(includeInactive: true);
      AppLogger.flowEnd('AdminProvider', 'Update Branch', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update branch',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Branch', success: false);
      return false;
    }
  }

  /// Toggle branch active status (delete/restore)
  Future<bool> toggleBranchStatus(int id) async {
    AppLogger.flowStart('AdminProvider', 'Toggle Branch Status');

    try {
      await _apiClient.delete('${ApiConstants.adminBranches}/$id');
      await loadBranches(includeInactive: true);
      AppLogger.flowEnd('AdminProvider', 'Toggle Branch Status', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to toggle branch status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Toggle Branch Status',
          success: false);
      return false;
    }
  }

  /// Load all courses (admin)
  Future<void> loadCourses(
      {String? search, bool includeInactive = false}) async {
    AppLogger.flowStart('AdminProvider', 'Load Courses');

    try {
      final queryParams = <String, dynamic>{
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (includeInactive) 'include_inactive': '1',
      };

      final response = await _apiClient.get(
        ApiConstants.adminCourses,
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load courses';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Load Courses', success: false);
        return;
      }

      _courses = data['courses'] ?? [];
      _error = null;
      notifyListeners();
      AppLogger.flowEnd('AdminProvider', 'Load Courses', success: true);
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to load courses',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('AdminProvider', 'Load Courses', success: false);
    }
  }

  /// Add new course
  Future<Map<String, dynamic>?> addCourse(Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Add Course');

    try {
      final response =
          await _apiClient.post(ApiConstants.adminCourses, data: data);
      await loadCourses(includeInactive: true);
      AppLogger.flowEnd('AdminProvider', 'Add Course', success: true);
      return response.data['course'];
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to add course',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Add Course', success: false);
      return null;
    }
  }

  /// Update course
  Future<bool> updateCourse(int id, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Update Course');

    try {
      await _apiClient.put('${ApiConstants.adminCourses}/$id', data: data);
      await loadCourses(includeInactive: true);
      AppLogger.flowEnd('AdminProvider', 'Update Course', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update course',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Course', success: false);
      return false;
    }
  }

  /// Toggle course status (delete/restore)
  Future<bool> toggleCourseStatus(int id) async {
    AppLogger.flowStart('AdminProvider', 'Toggle Course Status');

    try {
      await _apiClient.delete('${ApiConstants.adminCourses}/$id');
      await loadCourses(includeInactive: true);
      AppLogger.flowEnd('AdminProvider', 'Toggle Course Status', success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to toggle course status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Toggle Course Status',
          success: false);
      return false;
    }
  }

  /// Get course detail including materials
  Future<Map<String, dynamic>?> getCourseDetail(int id) async {
    AppLogger.flowStart('AdminProvider', 'Get Course Detail');

    try {
      final response = await _apiClient.get('${ApiConstants.adminCourses}/$id');
      final data = response.data as Map<String, dynamic>;
      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load course details';
        notifyListeners();
        AppLogger.flowEnd('AdminProvider', 'Get Course Detail', success: false);
        return null;
      }
      _error = null;
      return data;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to get course detail',
          error: e, stackTrace: stackTrace);
      notifyListeners();
      AppLogger.flowEnd('AdminProvider', 'Get Course Detail', success: false);
      return null;
    }
  }

  /// Add course material
  Future<Map<String, dynamic>?> addCourseMaterial(
      int courseId, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Add Course Material');
    try {
      final response = await _apiClient.post(
        '${ApiConstants.adminCourses}/$courseId/materials',
        data: data,
      );
      AppLogger.flowEnd('AdminProvider', 'Add Course Material', success: true);
      return response.data['material'];
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to add material',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Add Course Material', success: false);
      return null;
    }
  }

  /// Update course material
  Future<bool> updateCourseMaterial(
      int materialId, Map<String, dynamic> data) async {
    AppLogger.flowStart('AdminProvider', 'Update Course Material');
    try {
      await _apiClient.put('${ApiConstants.adminMaterials}/$materialId',
          data: data);
      AppLogger.flowEnd('AdminProvider', 'Update Course Material',
          success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to update material',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Update Course Material',
          success: false);
      return false;
    }
  }

  /// Toggle material status
  Future<bool> toggleMaterialStatus(int materialId) async {
    AppLogger.flowStart('AdminProvider', 'Toggle Material Status');
    try {
      await _apiClient.delete('${ApiConstants.adminMaterials}/$materialId');
      AppLogger.flowEnd('AdminProvider', 'Toggle Material Status',
          success: true);
      return true;
    } catch (e, stackTrace) {
      _error = e.toString().replaceAll('ApiException: ', '');
      AppLogger.error('AdminProvider', 'Failed to toggle material status',
          error: e, stackTrace: stackTrace);
      AppLogger.flowEnd('AdminProvider', 'Toggle Material Status',
          success: false);
      return false;
    }
  }

  @override
  void dispose() {
    AppLogger.debug('AdminProvider', 'Disposed');
    super.dispose();
  }
}
