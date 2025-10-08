import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _userKey = 'current_user';

  Future<bool> login(String email, String password) async {
    // Simple demo auth - in real app, connect to backend
    if (email.isNotEmpty && password.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, email);
      return true;
    }
    return false;
  }

  Future<bool> register(String email, String password, String name) async {
    // Simple demo registration
    if (email.isNotEmpty && password.isNotEmpty && name.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, email);
      await prefs.setString('user_name', name);
      return true;
    }
    return false;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userKey);
  }

  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userKey);
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_name');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove('user_name');
  }
}
