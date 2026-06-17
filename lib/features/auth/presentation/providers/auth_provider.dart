import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../../core/utils/app_logger.dart';

/// Auth Provider - Manage authentication state with comprehensive logging
class AuthProvider with ChangeNotifier {
  final AuthRepository _repository;

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({required AuthRepository repository})
      : _repository = repository {
    AppLogger.debug('AuthProvider', 'Initialized');
  }

  // Getters
  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void updateUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  // Form fields
  String _identifier = '';
  String _password = '';
  bool _remember = false;

  String get identifier => _identifier;
  String get password => _password;
  bool get remember => _remember;

  /// Initialize - check for existing session
  Future<void> initialize() async {
    AppLogger.flowStart('AuthProvider', 'Initialize');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      AppLogger.flowStep('AuthProvider', 'Checking for existing session');

      _user = await _repository.getCurrentUser();

      if (_user != null) {
        AppLogger.auth(
            'SESSION_RESTORED', 'User: ${_user!.email}, Role: ${_user!.role}');
        AppLogger.stateChange(this, 'Authenticated', details: {
          'user_id': _user!.id,
          'email': _user!.email,
          'role': _user!.role,
        });
      } else {
        AppLogger.auth('NO_SESSION', 'No existing session found');
        AppLogger.stateChange(this, 'Not Authenticated');
      }

      _isLoading = false;
      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Initialize', success: true);
    } catch (e, stackTrace) {
      AppLogger.error('AuthProvider', 'Failed to initialize',
          error: e, stackTrace: stackTrace);

      _isLoading = false;
      _errorMessage = 'Failed to load session';
      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Initialize', success: false);
    }
  }

  /// Set identifier
  void setIdentifier(String value) {
    AppLogger.debug(
        'AuthProvider', 'Identifier set: ${value.isNotEmpty ? "***" : ""}');
    _identifier = value;
    _errorMessage = null;
    notifyListeners();
  }

  /// Set password
  void setPassword(String value) {
    AppLogger.debug(
        'AuthProvider', 'Password set: ${value.isNotEmpty ? "***" : ""}');
    _password = value;
    _errorMessage = null;
    notifyListeners();
  }

  /// Set remember me
  void setRemember(bool value) {
    AppLogger.debug('AuthProvider', 'Remember me: $value');
    _remember = value;
    notifyListeners();
  }

  /// Login
  Future<bool> login() async {
    AppLogger.flowStart('AuthProvider', 'Login');

    if (_identifier.isEmpty || _password.isEmpty) {
      AppLogger.warning(
          'AuthProvider', 'Login attempted with empty credentials');
      _errorMessage = 'Please enter email/phone and password';
      notifyListeners();
      AppLogger.flowEnd('AuthProvider', 'Login', success: false);
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'login'});

    try {
      AppLogger.flowStep('AuthProvider', 'Calling repository login');

      final result = await _repository.login(
        identifier: _identifier,
        password: _password,
        remember: _remember,
      );

      AppLogger.flowStep('AuthProvider', 'Processing login result');

      if (result['success'] == true) {
        _user = result['user'] as UserModel;

        AppLogger.auth('LOGIN_COMPLETE',
            'User logged in: ${_user!.email}, Role: ${_user!.role}');

        _isLoading = false;
        _errorMessage = null;

        AppLogger.stateChange(this, 'Authenticated', details: {
          'user_id': _user!.id,
          'email': _user!.email,
          'role': _user!.role,
        });

        notifyListeners();

        AppLogger.flowEnd('AuthProvider', 'Login', success: true);
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Login failed';

        AppLogger.authError('LOGIN_FAILED', _errorMessage!);

        _isLoading = false;

        AppLogger.stateChange(this, 'Error', details: {'error': _errorMessage});

        notifyListeners();

        AppLogger.flowEnd('AuthProvider', 'Login', success: false);
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.authError('LOGIN_ERROR', 'Unexpected error during login',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _errorMessage});

      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Login', success: false);
      return false;
    }
  }

  /// Signup
  Future<bool> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    AppLogger.flowStart('AuthProvider', 'Signup');

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    AppLogger.stateChange(this, 'Loading', details: {'action': 'signup'});

    try {
      AppLogger.flowStep('AuthProvider', 'Calling repository signup');

      final result = await _repository.signup(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        confirmPassword: confirmPassword,
      );

      AppLogger.flowStep('AuthProvider', 'Processing signup result');

      if (result['success'] == true) {
        _user = result['user'] as UserModel;

        AppLogger.auth('SIGNUP_COMPLETE',
            'User signed up: ${_user!.email}, Role: ${_user!.role}');

        _isLoading = false;
        _errorMessage = null;

        AppLogger.stateChange(this, 'Authenticated', details: {
          'user_id': _user!.id,
          'email': _user!.email,
          'role': _user!.role,
        });

        notifyListeners();

        AppLogger.flowEnd('AuthProvider', 'Signup', success: true);
        return true;
      } else {
        _errorMessage = result['error'] ?? 'Signup failed';

        AppLogger.authError('SIGNUP_FAILED', _errorMessage!);

        _isLoading = false;

        AppLogger.stateChange(this, 'Error', details: {'error': _errorMessage});

        notifyListeners();

        AppLogger.flowEnd('AuthProvider', 'Signup', success: false);
        return false;
      }
    } catch (e, stackTrace) {
      _errorMessage = e
          .toString()
          .replaceAll('ApiException: ', '')
          .replaceAll('Exception: ', '');

      AppLogger.authError('SIGNUP_ERROR', 'Unexpected error during signup',
          error: e, stackTrace: stackTrace);

      _isLoading = false;

      AppLogger.stateChange(this, 'Error', details: {'error': _errorMessage});

      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Signup', success: false);
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    AppLogger.flowStart('AuthProvider', 'Logout');

    try {
      AppLogger.flowStep('AuthProvider', 'Calling repository logout');

      await _repository.logout();

      AppLogger.auth('LOGOUT_COMPLETE', 'User logged out');

      _user = null;
      _identifier = '';
      _password = '';
      _remember = false;
      _errorMessage = null;

      AppLogger.stateChange(this, 'Not Authenticated');

      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Logout', success: true);
    } catch (e, stackTrace) {
      AppLogger.error('AuthProvider', 'Failed to logout',
          error: e, stackTrace: stackTrace);

      // Still clear local state even if logout fails
      _user = null;
      _identifier = '';
      _password = '';
      _remember = false;
      notifyListeners();

      AppLogger.flowEnd('AuthProvider', 'Logout', success: false);
    }
  }

  /// Clear error
  void clearError() {
    AppLogger.debug('AuthProvider', 'Clearing error message');
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    AppLogger.debug('AuthProvider', 'Disposed');
    super.dispose();
  }
}
