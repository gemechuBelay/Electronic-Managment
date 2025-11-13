import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userEmailKey = 'userEmail';
  static const String _userNameKey = 'userName';
  static const String _userRoleKey = 'userRole';
  static const String _userDepartmentKey = 'userDepartment';
  static const String _rememberMeKey = 'rememberMe';
  static const String _userPhoneKey = 'userPhone';
  static const String _userGenderKey = 'userGender';

  // Save login data
  static Future<void> saveLoginData({
    required String email,
    required String name,
    required String role,
    required String department,
    required bool rememberMe,
    String phone = '',
    String gender = 'Male',
  }) async {
    final prefs = await SharedPreferences.getInstance();

    if (rememberMe) {
      await prefs.setBool(_isLoggedInKey, true);
      await prefs.setString(_userEmailKey, email);
      await prefs.setString(_userNameKey, name);
      await prefs.setString(_userRoleKey, role);
      await prefs.setString(_userDepartmentKey, department);
      await prefs.setString(_userPhoneKey, phone);
      await prefs.setString(_userGenderKey, gender);
    }
    await prefs.setBool(_rememberMeKey, rememberMe);
  }

  // Get saved login data
  static Future<Map<String, dynamic>> getSavedLoginData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'isLoggedIn': prefs.getBool(_isLoggedInKey) ?? false,
      'email': prefs.getString(_userEmailKey) ?? '',
      'name': prefs.getString(_userNameKey) ?? '',
      'role': prefs.getString(_userRoleKey) ?? '',
      'department': prefs.getString(_userDepartmentKey) ?? '',
      'phone': prefs.getString(_userPhoneKey) ?? '',
      'gender': prefs.getString(_userGenderKey) ?? 'Male',
      'rememberMe': prefs.getBool(_rememberMeKey) ?? false,
    };
  }

  // Clear login data (logout)
  static Future<void> clearLoginData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userRoleKey);
    await prefs.remove(_userDepartmentKey);
    await prefs.remove(_userPhoneKey);
    await prefs.remove(_userGenderKey);
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }
}
