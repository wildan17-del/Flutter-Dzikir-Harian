import 'package:flutter/foundation.dart';

import '../config/supabase_config.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';

/// State autentikasi: login, register, logout (Supabase Auth).
class AuthProvider extends ChangeNotifier {
  final AuthService _auth = AuthService();

  bool _sudahLogin = false;
  bool _siap = false;
  String? _username;
  String? _userId;

  bool get sudahLogin => _sudahLogin;
  bool get siap => _siap;
  String? get username => _username;
  String? get userId => _userId;

  /// Cek status login saat app dibuka (sesi Supabase tersimpan otomatis).
  Future<void> muat() async {
    if (!SupabaseConfig.terkonfigurasi) {
      _siap = true;
      notifyListeners();
      return;
    }

    _userId = _auth.userAktif?.id;
    _sudahLogin = _auth.sudahMasuk;
    if (_sudahLogin) {
      await SyncService.instance.sinkronSaatMulai();
      _username = _auth.usernameSaatIni;
    }
    _siap = true;
    notifyListeners();
  }

  /// Daftar. Return null = sukses langsung masuk.
  Future<String?> daftar(String username, String email, String password) async {
    final error = await _auth.daftar(username, email, password);
    if (error != null) return error;

    // Kalau project mewajibkan verifikasi email, session masih null.
    if (!_auth.sudahMasuk) {
      return 'Akun dibuat. Cek email untuk verifikasi, lalu login.';
    }

    await SyncService.instance.siapkanSetelahLogin();
    _sudahLogin = true;
    _userId = _auth.userAktif?.id;
    _username = _auth.usernameSaatIni ?? username.trim();
    notifyListeners();
    return null;
  }

  /// Login. Return null = sukses.
  Future<String?> login(String email, String password) async {
    final error = await _auth.login(email, password);
    if (error != null) return error;

    await SyncService.instance.siapkanSetelahLogin();
    _sudahLogin = true;
    _userId = _auth.userAktif?.id;
    _username = _auth.usernameSaatIni;
    notifyListeners();
    return null;
  }

  /// Logout + bersihkan data lokal user.
  Future<void> logout() async {
    try {
      await _auth.logout();
    } catch (_) {
      // tetap bersihkan lokal walau request logout gagal
    }
    await SyncService.instance.bersihkanSetelahLogout();
    _sudahLogin = false;
    _userId = null;
    _username = null;
    notifyListeners();
  }
}
