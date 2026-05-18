import 'package:flutter/material.dart';
import '../services/shared_pref.dart';

class AuthProvider extends ChangeNotifier {
  final SharedPref _sharedPref = SharedPref();
  bool _isAuthenticated = false;
  String _username = '';
  bool _isLoading = false;

  bool get isAuthenticated => _isAuthenticated;
  String get username => _username;
  bool get isLoading => _isLoading;

  Future<void> checkLoginStatus() async {
    _isLoading = true;
    _isAuthenticated = await _sharedPref.isLoggedIn();
    if (_isAuthenticated) {
      _username = await _sharedPref.getUsername();
    }
    _isLoading = false;
    notifyListeners();
  }

  // Fungsi untuk mendaftarkan akun baru
  Future<void> register(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    await _sharedPref.registerUser(username, password);
    _isLoading = false;
    notifyListeners();
  }

  // Fungsi login dengan pengecekan ganda (Akun register ATAU default NIM)
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    final regData = await _sharedPref.getRegisteredUser();
    
    // Bisa login lewat akun terdaftar ATAU pakai password 3 digit NIM (001)
    if ((username == regData['username'] && password == regData['password']) || (password == '001')) {
      await _sharedPref.saveSession(username);
      _username = username;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _sharedPref.clearSession();
    _isAuthenticated = false;
    _username = '';
    notifyListeners();
  }
}
