import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _visitorTokenKey = 'visitorToken';

  /// Save visitor token
  static Future<void> saveVisitorToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_visitorTokenKey, token);
  }

  /// Fetch visitor token
  static Future<String?> getVisitorToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_visitorTokenKey);
  }

  /// Clear visitor token (optional)
  static Future<void> clearVisitorToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_visitorTokenKey);
  }
}
