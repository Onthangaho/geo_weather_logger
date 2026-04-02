import 'package:flutter/foundation.dart';
import 'package:geo_weather_logger/data/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null && _errorMessage!.isNotEmpty;
  String? get currentUserEmail => _authService.currentUser?.email;
  String? get currentUserId => _authService.currentUser?.uid;
  DateTime? get lastSignInTime => _authService.lastSignInTime;
  bool get isSignedIn => _authService.isSignedIn;
  // Expose the auth state changes stream
  Stream<Object?> get authStateChanges => _authService.authStateChanges;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.register(email, password);
      return true;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.login(email, password);
      return true;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.logout();
      return true;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _authService.resetPassword(email);
      return true;
    } catch (e) {
      _errorMessage = _normalizeError(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //this method is used to validate the persistent session of the user and if the session is expired then it will logout the user and return an error message
  Future<String?> validatePersistendSession() async {
    final user = _authService.currentUser;
    if (user == null) {
      return null;
    }
    try {
      await user.reload();
      return null;
    } catch (e) {
      await _authService.logout();
      return 'Session expired. Please log in again.';
    }
  }

  String _normalizeError(Object error) {
    final message = error.toString();
    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }
    return message;
  }
}
