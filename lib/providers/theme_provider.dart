import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optimized provider for managing app theme (light/dark mode)
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  bool _isDarkMode = false;
  bool _isLoading = true;
  
  // Debounce timer for theme changes
  Timer? _debounceTimer;
  SharedPreferences? _prefs;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _isDarkMode;
  bool get isLoading => _isLoading;

  ThemeProvider() {
    _initialize();
  }

  /// Initialize theme provider
  Future<void> _initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final isDark = _prefs!.getBool('is_dark_mode') ?? false;
      _isDarkMode = isDark;
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading theme preference: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle between light and dark theme (optimized with debouncing)
  void toggleTheme() {
    // Cancel any pending debounce
    _debounceTimer?.cancel();
    
    // Update state immediately for instant UI feedback
    _isDarkMode = !_isDarkMode;
    _themeMode = _isDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    
    // Debounce the save operation to avoid excessive writes
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _saveThemePreference();
    });
  }

  /// Set theme mode (optimized)
  void setThemeMode(ThemeMode mode) {
    // Cancel any pending debounce
    _debounceTimer?.cancel();
    
    // Update state immediately
    _themeMode = mode;
    _isDarkMode = mode == ThemeMode.dark;
    notifyListeners();
    
    // Debounce the save operation
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _saveThemePreference();
    });
  }

  /// Save theme preference to storage (debounced)
  Future<void> _saveThemePreference() async {
    try {
      if (_prefs == null) {
        _prefs = await SharedPreferences.getInstance();
      }
      await _prefs!.setBool('is_dark_mode', _isDarkMode);
    } catch (e) {
      print('Error saving theme preference: $e');
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}


