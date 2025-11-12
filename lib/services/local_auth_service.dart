import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Local authentication service for demo purposes
/// Stores user data in SharedPreferences instead of Firebase
class LocalAuthService {
  static const String _usersKey = 'local_users';
  static const String _currentUserIdKey = 'current_user_id';
  
  /// Get all users from local storage
  Future<Map<String, Map<String, dynamic>>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    if (usersJson == null) {
      return {};
    }
    final Map<String, dynamic> decoded = jsonDecode(usersJson);
    return decoded.map((key, value) => MapEntry(key, value as Map<String, dynamic>));
  }
  
  /// Save users to local storage
  Future<void> _saveUsers(Map<String, Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }
  
  /// Get current user ID
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }
  
  /// Set current user ID
  Future<void> setCurrentUserId(String? userId) async {
    final prefs = await SharedPreferences.getInstance();
    if (userId == null) {
      await prefs.remove(_currentUserIdKey);
    } else {
      await prefs.setString(_currentUserIdKey, userId);
    }
  }
  
  /// Sign up with email and password
  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    try {
      final users = await getUsers();
      
      // Check if user already exists
      for (var userData in users.values) {
        if (userData['email'] == email) {
          throw Exception('email-already-in-use');
        }
      }
      
      // Create new user
      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      final user = User(
        id: userId,
        email: email,
        name: name,
        role: role,
        createdAt: DateTime.now(),
      );
      
      // Store user with password
      users[userId] = {
        'user': user.toLocalJson(),
        'password': password, // In production, hash this!
      };
      
      await _saveUsers(users);
      return userId;
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }
  
  /// Sign in with email and password
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final users = await getUsers();
      
      // Find user by email
      String? userId;
      Map<String, dynamic>? userData;
      
      for (var entry in users.entries) {
        if (entry.value['user']['email'] == email) {
          userId = entry.key;
          userData = entry.value;
          break;
        }
      }
      
      if (userId == null || userData == null) {
        throw Exception('user-not-found');
      }
      
      // Check password
      if (userData['password'] != password) {
        throw Exception('wrong-password');
      }
      
      return userId;
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    await setCurrentUserId(null);
  }
  
  /// Get user data
  Future<User?> getUserData(String userId) async {
    try {
      final users = await getUsers();
      final userData = users[userId];
      
      if (userData == null) {
        return null;
      }
      
      return User.fromLocalJson(userData['user']);
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }
  
  /// Update user data
  Future<bool> updateUserData(String userId, Map<String, dynamic> data) async {
    try {
      final users = await getUsers();
      final userData = users[userId];
      
      if (userData == null) {
        return false;
      }
      
      final user = User.fromLocalJson(userData['user']);
      final updatedUser = User(
        id: user.id,
        email: data['email'] ?? user.email,
        name: data['name'] ?? user.name,
        role: user.role,
        xp: data['xp'] ?? user.xp,
        badges: data['badges'] ?? user.badges,
        profilePicUrl: data['profilePicUrl'] ?? user.profilePicUrl,
        skills: data['skills'] ?? user.skills,
        createdAt: user.createdAt,
      );
      
      userData['user'] = updatedUser.toLocalJson();
      users[userId] = userData;
      await _saveUsers(users);
      
      return true;
    } catch (e) {
      print('Error updating user data: $e');
      return false;
    }
  }
  
  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final userId = await getCurrentUserId();
    return userId != null;
  }
}

