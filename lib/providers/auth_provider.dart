import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// State autentikasi: login, register, logout.
class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();

  bool _sudahLogin = false;
  bool _terdaftar = false;
  bool _siap = false;
  String? _username;

  bool get sudahLogin => _sudahLogin;
  bool get terdaftar => _terdaftar;
  bool get siap => _siap;
  String? get username => _username;

  /// Cek status login saat app dibuka.
  Future<void> muat() async {
    _terdaftar = await _auth.terdaftar();
    _sudahLogin = await _auth.sudahLogin();
    if (_sudahLogin) {
      _username = await _auth.usernameSaatIni();
    }
    _siap = true;
    notifyListeners();
  }

  /// Daftar. Return null = sukses.
  Future<String?> daftar(String username, String password) async {
    final error = await _auth.daftar(username, password);
    if (error == null) {
      _terdaftar = true;
      _sudahLogin = true;
      _username = username.trim();
      notifyListeners();
    }
    return error;
  }

  /// Login. Return null = sukses.
  Future<String?> login(String username, String password) async {
    final error = await _auth.login(username, password);
    if (error == null) {
      _sudahLogin = true;
      _username = username.trim();
      notifyListeners();
    }
    return error;
  }

  /// Logout.
  Future<void> logout() async {
    await _auth.logout();
    _sudahLogin = false;
    _username = null;
    notifyListeners();
  }
}
