import 'package:supabase_flutter/supabase_flutter.dart';

/// Autentikasi pakai Supabase Auth (email + password).
class AuthService {
  SupabaseClient get _client => Supabase.instance.client;
  GoTrueClient get _auth => _client.auth;

  User? get userAktif => _auth.currentUser;

  /// Ada sesi login aktif?
  bool get sudahMasuk => _auth.currentSession != null;

  String? get usernameSaatIni {
    final user = userAktif;
    if (user == null) return null;
    final meta = user.userMetadata;
    final nama = meta?['username'];
    if (nama is String && nama.isNotEmpty) return nama;
    return user.email;
  }

  /// Login. Return null kalau sukses, pesan error kalau gagal.
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on AuthException catch (e) {
      return _pesanError(e.message);
    } catch (_) {
      return 'Gagal terhubung ke server. Periksa koneksi internet.';
    }
  }

  /// Daftar akun baru. Return null kalau sukses (sesi langsung aktif),
  /// pesan error/instruksi kalau gagal atau perlu verifikasi email.
  Future<String?> daftar(String username, String email, String password) async {
    if (username.trim().length < 3) {
      return 'Username minimal 3 karakter';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter';
    }

    try {
      await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'username': username.trim()},
      );
      return null;
    } on AuthException catch (e) {
      return _pesanError(e.message);
    } catch (_) {
      return 'Gagal terhubung ke server. Periksa koneksi internet.';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _pesanError(String pesan) {
    final p = pesan.toLowerCase();
    if (p.contains('invalid login credentials')) {
      return 'Email atau password salah';
    }
    if (p.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Cek inbox email kamu.';
    }
    if (p.contains('user already registered') ||
        p.contains('already been registered')) {
      return 'Email sudah terdaftar, langsung login saja';
    }
    if (p.contains('password should be at least')) {
      return 'Password minimal 6 karakter';
    }
    if (p.contains('unable to validate email') ||
        p.contains('invalid email') ||
        p.contains('email address is invalid')) {
      return 'Format email tidak valid';
    }
    if (p.contains('rate limit') || p.contains('too many')) {
      return 'Terlalu banyak percobaan, coba lagi nanti';
    }
    if (p.contains('network') ||
        p.contains('socket') ||
        p.contains('failed host lookup')) {
      return 'Tidak ada koneksi internet';
    }
    return pesan;
  }
}
