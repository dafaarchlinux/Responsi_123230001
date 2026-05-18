import 'package:shared_preferences/shared_preferences.dart';

class SharedPref {
  // Simpan data akun terdaftar baru
  Future<void> registerUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reg_username', username);
    await prefs.setString('reg_password', password);
  }

  // Ambil data akun yang sudah terdaftar
  Future<Map<String, String>> getRegisteredUser() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'username': prefs.getString('reg_username') ?? '',
      'password': prefs.getString('reg_password') ?? '',
    };
  }

  Future<void> saveSession(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLogin', true);
    await prefs.setString('username', username);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLogin') ?? false;
  }

  Future<String> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('username') ?? '';
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLogin');
    await prefs.remove('username');
  }
}
