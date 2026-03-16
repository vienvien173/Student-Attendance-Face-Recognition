import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // ==========================
  // TOKEN
  // ==========================
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("jwt_token", token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("jwt_token");
  }

  // ==========================
  // USER INFO
  // ==========================
  Future<void> saveUserInfo(
      String userId, String name, String email, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("user_id", userId);
    await prefs.setString("name", name);
    await prefs.setString("email", email);
    await prefs.setString("role", role);
  }


  Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("user_id", userId);
  }

  // ==========================
  // GETTERS
  // ==========================
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

  Future<String?> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("name");
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("email");
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("role");
  }

  // ==========================
  // LOGOUT
  // ==========================
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
