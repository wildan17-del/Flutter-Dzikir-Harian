import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_storage.dart' as lokal;

/// Sinkronisasi data aplikasi ke tabel Supabase `user_data` (satu baris per user).
/// Lokal (SharedPreferences) tetap dipakai sebagai cache, cloud jadi penyimpan utama.
class SyncService {
  SyncService._();

  static final SyncService instance = SyncService._();

  Timer? _timer;
  bool _sedangDorong = false;
  bool _ulangiDorong = false;

  SupabaseClient get _client => Supabase.instance.client;
  String? get _uid => _client.auth.currentUser?.id;

  static const _kProgres = 'progres_harian';
  static const _kStreak = 'streak';
  static const _kTerakhir = 'tanggal_terakhir';
  static const _kFavorit = 'favorit';
  static const _kTarget = 'target_harian';
  static const _kTargetPerDzikir = 'target_per_dzikir';
  static const _kDzikirKustom = 'dzikir_kustom';
  static const _kAchievements = 'achievements';
  static const _kTotalDzikir = 'total_dzikir';
  static const _kTargetTercapai = 'target_tercapai_count';
  static const _kDark = 'settings_dark';
  static const _kFontArab = 'settings_font_arab';
  static const _kGetar = 'settings_getar';
  static const _kUserId = 'auth_user_id';
  static const _kDirty = 'sync_dirty';

  // ---------- Helper ----------
  Map<String, dynamic> _decodeMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final hasil = jsonDecode(raw);
      if (hasil is Map<String, dynamic>) return hasil;
      return {};
    } catch (_) {
      return {};
    }
  }

  List<dynamic> _decodeList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final hasil = jsonDecode(raw);
      if (hasil is List) return hasil;
      return [];
    } catch (_) {
      return [];
    }
  }

  List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  // ---------- Ambil data dari cloud ----------
  Future<Map<String, dynamic>?> ambilDariCloud() async {
    final uid = _uid;
    if (uid == null) return null;
    final row = await _client
        .from('user_data')
        .select()
        .eq('user_id', uid)
        .maybeSingle();
    return row;
  }

  // ---------- Kumpulkan data lokal -> payload cloud ----------
  Future<Map<String, dynamic>> _kumpulkanDataLokal() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'progres_harian': _decodeMap(prefs.getString(_kProgres)),
      'streak': prefs.getInt(_kStreak) ?? 0,
      'tanggal_terakhir': prefs.getString(_kTerakhir),
      'favorit': prefs.getStringList(_kFavorit) ?? <String>[],
      'target_harian': prefs.getInt(_kTarget) ?? 100,
      'target_per_dzikir': _decodeMap(prefs.getString(_kTargetPerDzikir)),
      'dzikir_kustom': _decodeList(prefs.getString(_kDzikirKustom)),
      'achievements': prefs.getStringList(_kAchievements) ?? <String>[],
      'total_dzikir': prefs.getInt(_kTotalDzikir) ?? 0,
      'target_tercapai_count': prefs.getInt(_kTargetTercapai) ?? 0,
      'settings': {
        'dark': prefs.getBool(_kDark) ?? false,
        'font_arab': prefs.getDouble(_kFontArab) ?? 28.0,
        'getar': prefs.getBool(_kGetar) ?? true,
      },
    };
  }

  // ---------- Tulis data cloud -> lokal ----------
  Future<void> _tulisKeLokal(Map<String, dynamic> row) async {
    final prefs = await SharedPreferences.getInstance();

    final progres = row['progres_harian'];
    await prefs.setString(
        _kProgres, jsonEncode(progres is Map ? progres : <String, dynamic>{}));

    await prefs.setInt(_kStreak, (row['streak'] as num?)?.toInt() ?? 0);

    final terakhir = row['tanggal_terakhir'] as String?;
    if (terakhir != null && terakhir.isNotEmpty) {
      await prefs.setString(_kTerakhir, terakhir);
    } else {
      await prefs.remove(_kTerakhir);
    }

    await prefs.setStringList(_kFavorit, _toStringList(row['favorit']));
    await prefs.setInt(_kTarget, (row['target_harian'] as num?)?.toInt() ?? 100);

    final targetPerDzikir = row['target_per_dzikir'];
    await prefs.setString(
        _kTargetPerDzikir,
        jsonEncode(
            targetPerDzikir is Map ? targetPerDzikir : <String, dynamic>{}));

    final kustom = row['dzikir_kustom'];
    await prefs.setString(_kDzikirKustom, jsonEncode(kustom is List ? kustom : []));

    await prefs.setStringList(
        _kAchievements, _toStringList(row['achievements']));
    await prefs.setInt(_kTotalDzikir, (row['total_dzikir'] as num?)?.toInt() ?? 0);
    await prefs.setInt(_kTargetTercapai,
        (row['target_tercapai_count'] as num?)?.toInt() ?? 0);

    final settings = row['settings'] is Map ? row['settings'] as Map : const {};
    await prefs.setBool(_kDark, settings['dark'] == true);
    final font = settings['font_arab'];
    await prefs.setDouble(_kFontArab, font is num ? font.toDouble() : 28.0);
    await prefs.setBool(_kGetar, settings['getar'] != false);

    await prefs.setBool(_kDirty, false);
  }

  // ---------- Dorong data lokal ke cloud ----------
  /// Return true kalau sukses.
  Future<bool> dorong() async {
    final uid = _uid;
    if (uid == null) return false;

    if (_sedangDorong) {
      _ulangiDorong = true;
      return true;
    }

    _sedangDorong = true;
    var sukses = false;
    try {
      final data = await _kumpulkanDataLokal();
      await _client.from('user_data').upsert({
        'user_id': uid,
        ...data,
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kDirty, false);
      sukses = true;
    } catch (e) {
      debugPrint('Sync dorong gagal: $e');
    } finally {
      _sedangDorong = false;
      if (_ulangiDorong) {
        _ulangiDorong = false;
        unawaited(dorong());
      }
    }
    return sukses;
  }

  /// Tandai data lokal berubah, lalu dorong ke cloud setelah jeda singkat
  /// (biar tidak spam request saat user tap dzikir cepat-cepat).
  void jadwalkanDorong() {
    SharedPreferences.getInstance().then((prefs) => prefs.setBool(_kDirty, true));
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 700), () {
      unawaited(dorong());
    });
  }

  // ---------- Sinkron setelah proses login/daftar ----------
  Future<void> siapkanSetelahLogin() async {
    final uid = _uid;
    if (uid == null) return;

    final prefs = await SharedPreferences.getInstance();
    final sebelumnya = prefs.getString(_kUserId);

    // Ganti akun di perangkat yang sama: buang data lokal lama.
    if (sebelumnya != uid) {
      await lokal.LocalStorage.hapusDataUser();
    }
    await prefs.setString(_kUserId, uid);

    try {
      await prefs.setBool(_kDirty, false);
      final row = await ambilDariCloud();
      if (row != null) {
        await _tulisKeLokal(row);
      } else {
        // User baru: buat baris awal dari data lokal saat ini.
        await prefs.setBool(_kDirty, true);
        await dorong();
      }
    } catch (e) {
      debugPrint('Sync awal gagal: $e');
    }
  }

  // ---------- Sinkron saat app dibuka dengan sesi tersimpan ----------
  Future<void> sinkronSaatMulai() async {
    final uid = _uid;
    if (uid == null) return;

    final prefs = await SharedPreferences.getInstance();
    final sebelumnya = prefs.getString(_kUserId);

    if (sebelumnya != null && sebelumnya != uid) {
      await lokal.LocalStorage.hapusDataUser();
      await prefs.setString(_kUserId, uid);
    } else if (sebelumnya == null) {
      await prefs.setString(_kUserId, uid);
    }

    try {
      final dirty = prefs.getBool(_kDirty) ?? false;
      if (dirty) {
        // Ada perubahan lokal yang belum terkirim -> kirim dulu.
        await dorong();
      } else {
        final row = await ambilDariCloud();
        if (row != null) {
          await _tulisKeLokal(row);
        } else {
          await prefs.setBool(_kDirty, true);
          await dorong();
        }
      }
    } catch (e) {
      // Offline / gagal: tetap pakai data lokal.
      debugPrint('Sync saat mulai gagal: $e');
    }
  }

  /// Bersihkan data lokal milik user saat logout.
  Future<void> bersihkanSetelahLogout() async {
    _timer?.cancel();
    await lokal.LocalStorage.hapusDataUser();
  }
}
