import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_interceptors.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/user_model.dart';

/// Auth Repository - Handle authentication operations with comprehensive logging
class AuthRepository {
  final ApiClient _apiClient;
  SharedPreferences? _prefs;

  AuthRepository({
    required ApiClient apiClient,
  }) : _apiClient = apiClient {
    _initPrefs();
  }

  Future<void> _initPrefs() async {
    try {
      AppLogger.flowStart('AuthRepository', 'Initialize SharedPreferences');
      _prefs = await SharedPreferences.getInstance();
      AppLogger.flowEnd('AuthRepository', 'Initialize SharedPreferences');
    } catch (e, stackTrace) {
      AppLogger.error(
          'AuthRepository', 'Failed to initialize SharedPreferences',
          error: e, stackTrace: stackTrace);
    }
  }

  Future<SharedPreferences> get _sharedPrefs async {
    if (_prefs == null) {
      await _initPrefs();
    }
    return _prefs ?? await SharedPreferences.getInstance();
  }

  /// Login with email/phone and password
  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
    bool remember = false,
  }) async {
    AppLogger.flowStart('AuthRepository', 'Login');
    AppLogger.auth(
        'LOGIN_ATTEMPT', 'Identifier: $identifier, Remember: $remember');

    try {
      AppLogger.flowStep('AuthRepository', 'Sending login request to API');

      final response = await _apiClient.post(
        ApiConstants.login,
        data: {
          'identifier': identifier,
          'password': password,
          'remember': remember,
        },
      );

      AppLogger.flowStep('AuthRepository', 'Parsing API response');

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        AppLogger.flowStep(
            'AuthRepository', 'Login successful, extracting user data');

        final userJson = data['user'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userJson);

        // Extract and store the token
        final token = data['token'] as String?;
        if (token != null) {
          final tokenPreview =
              token.length > 20 ? token.substring(0, 20) : token;
          AppLogger.auth('LOGIN_SUCCESS', 'Token received: $tokenPreview...');
        } else {
          AppLogger.warning('AuthRepository', 'No token in login response');
        }

        AppLogger.auth('LOGIN_SUCCESS',
            'User: ${user.email}, Role: ${user.role}, ID: ${user.id}');

        // Store user session and token
        AppLogger.flowStep('AuthRepository', 'Storing user session locally');

        final prefs = await _sharedPrefs;
        await prefs.setString('user_id', user.id.toString());
        await prefs.setString('user_role', user.role);
        await prefs.setString('user_email', user.email);
        await prefs.setString('user_name', user.fullName);
        if (token != null) {
          await prefs.setString('auth_token', token);
        }

        // Ensure subsequent requests use the latest token
        ApiInterceptors.clearToken();

        AppLogger.debug('AuthRepository',
            'Session stored: user_id=${user.id}, role=${user.role}, token=${token != null}');

        AppLogger.flowEnd('AuthRepository', 'Login', success: true);

        return {
          'success': true,
          'user': user,
          'token': token,
        };
      } else {
        AppLogger.authError('LOGIN_FAILED', data['error'] ?? 'Unknown error');
        AppLogger.flowEnd('AuthRepository', 'Login', success: false);

        return {
          'success': false,
          'error': data['error'] ?? 'Login failed',
        };
      }
    } on UnauthorizedException catch (e) {
      AppLogger.authError('LOGIN_FAILED', 'Invalid credentials', error: e);
      AppLogger.flowEnd('AuthRepository', 'Login', success: false);

      return {
        'success': false,
        'error': 'Invalid email/phone or password',
      };
    } on ApiException catch (e) {
      AppLogger.authError('LOGIN_FAILED', 'API error: ${e.message}', error: e);
      AppLogger.flowEnd('AuthRepository', 'Login', success: false);

      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      AppLogger.authError('LOGIN_FAILED', 'Unexpected error', error: e);
      AppLogger.flowEnd('AuthRepository', 'Login', success: false);

      return {
        'success': false,
        'error': 'An unexpected error occurred during login',
      };
    }
  }

  /// Signup with user details
  Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    AppLogger.flowStart('AuthRepository', 'Signup');
    AppLogger.auth('SIGNUP_ATTEMPT', 'Email: $email, Phone: $phone');

    try {
      AppLogger.flowStep('AuthRepository', 'Sending signup request to API');

      final response = await _apiClient.post(
        ApiConstants.signup,
        data: {
          'full_name': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          'confirm_password': confirmPassword,
        },
      );

      AppLogger.flowStep('AuthRepository', 'Parsing API response');

      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true) {
        AppLogger.flowStep(
            'AuthRepository', 'Signup successful, extracting user data');

        final userJson = data['user'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userJson);

        AppLogger.auth('SIGNUP_SUCCESS',
            'User: ${user.email}, Role: ${user.role}, ID: ${user.id}');

        // Store user session
        AppLogger.flowStep('AuthRepository', 'Storing user session locally');

        final prefsShared = await _sharedPrefs;
        await prefsShared.setString('user_id', user.id.toString());
        await prefsShared.setString('user_role', user.role);
        await prefsShared.setString('user_email', user.email);
        await prefsShared.setString('user_name', user.fullName);

        AppLogger.debug('AuthRepository',
            'Session stored: user_id=${user.id}, role=${user.role}');

        AppLogger.flowEnd('AuthRepository', 'Signup', success: true);

        return {
          'success': true,
          'user': user,
        };
      } else {
        AppLogger.authError('SIGNUP_FAILED', data['error'] ?? 'Unknown error');
        AppLogger.flowEnd('AuthRepository', 'Signup', success: false);

        return {
          'success': false,
          'error': data['error'] ?? 'Signup failed',
        };
      }
    } on ApiException catch (e) {
      AppLogger.authError('SIGNUP_FAILED', 'API error: ${e.message}', error: e);
      AppLogger.flowEnd('AuthRepository', 'Signup', success: false);

      return {
        'success': false,
        'error': e.message,
      };
    } catch (e) {
      AppLogger.authError('SIGNUP_FAILED', 'Unexpected error', error: e);
      AppLogger.flowEnd('AuthRepository', 'Signup', success: false);

      return {
        'success': false,
        'error': 'An unexpected error occurred during signup',
      };
    }
  }

  /// Logout
  Future<void> logout() async {
    AppLogger.flowStart('AuthRepository', 'Logout');

    try {
      AppLogger.flowStep('AuthRepository', 'Sending logout request to API');

      await _apiClient.post(ApiConstants.logout);

      AppLogger.auth('LOGOUT_SUCCESS', 'User logged out successfully');
    } catch (e) {
      // Continue with local logout even if API call fails
      AppLogger.warning('AuthRepository',
          'Logout API call failed, continuing with local logout',
          error: e);
    } finally {
      // Clear stored session and token
      AppLogger.flowStep('AuthRepository', 'Clearing local session');

      final prefsShared = await _sharedPrefs;
      await prefsShared.remove('user_id');
      await prefsShared.remove('user_role');
      await prefsShared.remove('user_email');
      await prefsShared.remove('user_name');
      await prefsShared.remove('auth_token');

      // Clear cached token in interceptor
      ApiInterceptors.clearToken();

      AppLogger.debug('AuthRepository', 'Local session and token cleared');
      AppLogger.flowEnd('AuthRepository', 'Logout', success: true);
    }
  }

  /// Get current user from storage
  Future<UserModel?> getCurrentUser() async {
    AppLogger.flowStart('AuthRepository', 'GetCurrentUser');

    try {
      final prefsShared = await _sharedPrefs;
      final userId = prefsShared.getString('user_id');
      final role = prefsShared.getString('user_role');
      final email = prefsShared.getString('user_email');
      final fullName = prefsShared.getString('user_name');

      AppLogger.debug('AuthRepository',
          'Stored session: user_id=$userId, role=$role, email=$email');

      if (userId != null && role != null) {
        AppLogger.auth('SESSION_FOUND', 'Restored session for user: $email');
        AppLogger.flowEnd('AuthRepository', 'GetCurrentUser', success: true);

        return UserModel(
          id: int.tryParse(userId) ?? 0,
          email: email ?? '',
          role: role,
          fullName: fullName ?? '',
        );
      }

      AppLogger.auth('NO_SESSION', 'No stored session found');
      AppLogger.flowEnd('AuthRepository', 'GetCurrentUser', success: true);

      return null;
    } catch (e) {
      AppLogger.error('AuthRepository', 'Failed to get current user', error: e);
      AppLogger.flowEnd('AuthRepository', 'GetCurrentUser', success: false);

      return null;
    }
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final prefsShared = await _sharedPrefs;
      final userId = prefsShared.getString('user_id');

      AppLogger.debug('AuthRepository', 'IsLoggedIn check: ${userId != null}');

      return userId != null;
    } catch (e) {
      AppLogger.error('AuthRepository', 'Failed to check login status',
          error: e);
      return false;
    }
  }

  /// Clear all stored data (for testing/debugging)
  Future<void> clearAllData() async {
    AppLogger.warning('AuthRepository', 'Clearing all stored data');

    try {
      final prefsShared = await _sharedPrefs;
      await prefsShared.clear();
      AppLogger.debug('AuthRepository', 'All data cleared');
    } catch (e) {
      AppLogger.error('AuthRepository', 'Failed to clear data', error: e);
    }
  }
}
