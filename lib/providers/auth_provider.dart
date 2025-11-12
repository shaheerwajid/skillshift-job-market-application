import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/local_auth_service.dart';

/// Provider for managing authentication state (LOCAL MODE - for demo)
class AuthProvider with ChangeNotifier {
  final LocalAuthService _authService = LocalAuthService();
  String? _currentUserId;
  User? _userData;
  bool _isLoading = false;
  String? _error;
  bool _rememberMe = false;

  String? get currentUserId => _currentUserId;
  User? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUserId != null && _userData != null;
  bool get rememberMe => _rememberMe;

  AuthProvider() {
    _loadRememberMe();
    _initAuth();
  }

  /// Load remember me preference
  Future<void> _loadRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    _rememberMe = prefs.getBool('remember_me') ?? false;
    notifyListeners();
  }

  /// Initialize auth - check if user is already logged in
  Future<void> _initAuth() async {
    try {
      final userId = await _authService.getCurrentUserId();
      if (userId != null) {
        _currentUserId = userId;
        await _loadUserData(userId);
      }
      notifyListeners();
    } catch (e) {
      print('Error initializing auth: $e');
    }
  }

  /// Load user data from local storage
  Future<void> _loadUserData(String userId) async {
    try {
      _userData = await _authService.getUserData(userId);
      if (_userData == null) {
        _error = 'User data not found. Please contact support.';
      }
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
      _error = 'Failed to load user data: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final userId = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        role: role,
      );

      if (userId != null) {
        _currentUserId = userId;
        await _authService.setCurrentUserId(userId);
        await _loadUserData(userId);
        
        // Check if userData was loaded successfully
        if (_userData == null && _error == null) {
          _error = 'Failed to load user profile. Please try again.';
        }
        
        _isLoading = false;
        notifyListeners();
        return _userData != null; // Return true only if userData is loaded
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final userId = await _authService.signIn(
        email: email,
        password: password,
      );

      if (userId != null) {
        _currentUserId = userId;
        await _authService.setCurrentUserId(userId);
        await _loadUserData(userId);
        
        // Check if userData was loaded successfully
        if (_userData == null && _error == null) {
          _error = 'Failed to load user profile. Please try again.';
        }
        
        // Save remember me preference
        _rememberMe = rememberMe;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('remember_me', rememberMe);
        
        _isLoading = false;
        notifyListeners();
        return _userData != null; // Return true only if userData is loaded
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();
      
      // Clear remember me
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('remember_me', false);
      _rememberMe = false;

      _currentUserId = null;
      _userData = null;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    print('Auth error: $error'); // Debug logging
    
    final errorString = error.toString();
    
    // Handle local auth errors
    if (errorString.contains('email-already-in-use')) {
      return 'An account already exists for that email. Please sign in instead.';
    }
    if (errorString.contains('user-not-found')) {
      return 'No user found for that email. Please check your email or sign up.';
    }
    if (errorString.contains('wrong-password')) {
      return 'Wrong password provided. Please try again.';
    }
    if (errorString.contains('invalid-email')) {
      return 'The email address is invalid. Please enter a valid email.';
    }
    
    return 'An error occurred: $errorString';
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

