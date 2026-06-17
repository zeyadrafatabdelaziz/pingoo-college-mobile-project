import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/course_model.dart';

/// Courses Provider with comprehensive logging
class CoursesProvider with ChangeNotifier {
  final ApiClient _apiClient;

  CoursesProvider({required ApiClient apiClient}) : _apiClient = apiClient {
    AppLogger.debug('CoursesProvider', 'Initialized');
  }

  List<CourseModel> _courses = [];
  bool _isLoading = false;
  String? _error;

  List<CourseModel> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCourses() async {
    AppLogger.flowStart('CoursesProvider', 'Load Courses');

    _isLoading = true;
    _error = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'loadCourses'});

    try {
      AppLogger.flowStep('CoursesProvider', 'Fetching courses from API');

      final response = await _apiClient.get(ApiConstants.courses);
      final data = response.data as Map<String, dynamic>;

      if (data['success'] != true) {
        _error = data['error']?.toString() ?? 'Failed to load courses';
        _isLoading = false;
        notifyListeners();
        AppLogger.flowEnd('CoursesProvider', 'Load Courses', success: false);
        return;
      }

      final coursesData = data['courses'] as List? ?? [];
      _courses = coursesData.map((json) => CourseModel.fromJson(json)).toList();

      AppLogger.info('CoursesProvider', 'Loaded ${_courses.length} courses');

      _isLoading = false;
      _error = null;

      AppLogger.stateChange(this, 'Loaded',
          details: {'courses_count': _courses.length});

      notifyListeners();

      AppLogger.flowEnd('CoursesProvider', 'Load Courses', success: true);
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('CoursesProvider', 'Failed to load courses',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _error});

      notifyListeners();

      AppLogger.flowEnd('CoursesProvider', 'Load Courses', success: false);
    }
  }

  Future<bool> enroll(int courseId) async {
    AppLogger.flowStart('CoursesProvider', 'Enroll in Course');
    AppLogger.userAction('CoursesProvider', 'Enroll in course $courseId');

    try {
      AppLogger.flowStep('CoursesProvider', 'Sending enrollment request');

      final response = await _apiClient.post(
        '${ApiConstants.courses}/$courseId/enroll',
      );
      final data = response.data as Map<String, dynamic>;
      final success = data['success'] == true;

      if (success) {
        AppLogger.info(
            'CoursesProvider', 'Successfully enrolled in course $courseId');
      } else {
        _error = data['error']?.toString() ?? 'Enrollment failed';
        AppLogger.warning('CoursesProvider',
            'Enrollment failed for course $courseId: ${_error ?? ''}');
        notifyListeners();
      }

      AppLogger.flowEnd('CoursesProvider', 'Enroll in Course',
          success: success);

      return success;
    } catch (e, stackTrace) {
      _error = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.error('CoursesProvider', 'Failed to enroll in course $courseId',
          error: e, stackTrace: stackTrace);

      notifyListeners();

      AppLogger.flowEnd('CoursesProvider', 'Enroll in Course', success: false);

      return false;
    }
  }

  @override
  void dispose() {
    AppLogger.debug('CoursesProvider', 'Disposed');
    super.dispose();
  }
}
