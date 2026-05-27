import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initAuth();
  }

  void _initAuth() {
    // Listen to stream for real-time updates and persistence
    _authService.user.listen((User? user) {
      debugPrint("AuthProvider: Stream fired. User: ${user?.email}");
      _user = user;
      notifyListeners();
    });
  }

  Future<String?> login(String username, String password) async {
    _setLoading(true);
    try {
      // Username in login is actually email for Firebase
      await _authService.login(username, password);
      // Listener will update _user
      return null;
    } catch (e) {
      debugPrint("Login error: $e");
      return _mapAuthError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register(
    String email,
    String username,
    String password,
  ) async {
    _setLoading(true);
    try {
      await _authService.register(email, username, password);
      return null;
    } catch (e) {
      debugPrint("Register error: $e");
      return _mapAuthError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> googleLogin() async {
    _setLoading(true);
    try {
      await _authService.signInWithGoogle();
      return null;
    } catch (e) {
      debugPrint("Google Sign-In error: $e");
      return "Google Sign-In failed. Please try again.";
    } finally {
      _setLoading(false);
    }
  }

  String _mapAuthError(dynamic error) {
    final e = error.toString().toLowerCase();
    if (e.contains('user-not-found') || e.contains('invalid-credential')) {
      return 'Invalid email or password.';
    } else if (e.contains('wrong-password')) {
      return 'Invalid password.';
    } else if (e.contains('email-already-in-use')) {
      return 'Email is already registered.';
    } else if (e.contains('weak-password')) {
      return 'Password should be at least 6 characters.';
    } else if (e.contains('invalid-email')) {
      return 'Please enter a valid email.';
    } else if (e.contains('network-request-failed')) {
      return 'No internet connection. Please check your emulator wifi.';
    }
    
    // Provide explicit error description for debugging unknown Firebase triggers
    final rawError = error.toString().split(']').last.trim();
    return 'Error: ${rawError.isNotEmpty ? rawError : 'Please try again.'}';
  }

  Future<void> logout() async {
    await _authService.logout();
    // Listener will update _user to null
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
