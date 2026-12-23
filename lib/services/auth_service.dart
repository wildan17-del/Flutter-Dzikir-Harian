import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Autentikasi lokal: register & login pakai SharedPreferences.
/// Password di-hash pakai SHA-256 sebelum disimpan.
class AuthService {
  static const _kUser = 'auth_user';

  String _hash(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<Map<String, String>?> _bacaUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUser);
    if (raw == null) return null;
    final Map<String, dynamic> data = jsonDecode(raw);
    return {
      'username': data['username'] as String,
      'password': data['password'] as String,
    };
  }

  /// Sudah pernah daftar?
  Future<bool> terdaftar() async {
    final user = await _bacaUser();
    return user != null;
  }

  /// Sudah login? (flag terpisah supaya tidak perlu isi ulang tiap buka app)
  Future<bool> sudahLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('auth_login') ?? false;
  }

  /// Daftar akun baru. Return null kalau sukses, pesan error kalau gagal.
  Future<String?> daftar(String username, String password) async {
    if (username.trim().length < 3) {
      return 'Username minimal 3 karakter';
    }
    if (password.length < 4) {
      return 'Password minimal 4 karakter';
    }

    final existing = await _bacaUser();
    if (existing != null) return 'Akun sudah ada, langsung login saja';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kUser,
      jsonEncode({
        'username': username.trim(),
        'password': _hash(password),
      }),
    );
    await prefs.setBool('auth_login', true);
    return null;
  }

  /// Login. Return null kalau sukses, pesan error kalau gagal.
  Future<String?> login(String username, String password) async {
    final user = await _bacaUser();
    if (user == null) return 'Belum ada akun, daftar dulu';

    if (user['username'] != username.trim()) {
      return 'Username salah';
    }
    if (user['password'] != _hash(password)) {
      return 'Password salah';
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auth_login', true);
    return null;
  }

  /// Logout.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auth_login', false);
  }

  /// Username yang sedang login.
  Future<String?> usernameSaatIni() async {
    final user = await _bacaUser();
    return user?['username'];
  }
}
