import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/dzikir.dart';

/// Penyimpanan lokal pakai SharedPreferences.
class LocalStorage {
  static const _kProgres = 'progres_harian';
  static const _kStreak = 'streak';
  static const _kTerakhir = 'tanggal_terakhir';
  static const _kFavorit = 'favorit';
  static const _kTarget = 'target_harian';
  static const _kTargetPerDzikir = 'target_per_dzikir';
  static const _kDzikirKustom = 'dzikir_kustom';

  /// Semua key data milik user yang disimpan lokal (untuk dibersihkan saat ganti akun/logout).
  static const kunciDataUser = [
    'progres_harian',
    'streak',
    'tanggal_terakhir',
    'favorit',
    'target_harian',
    'target_per_dzikir',
    'dzikir_kustom',
    'achievements',
    'total_dzikir',
    'target_tercapai_count',
    'settings_dark',
    'settings_font_arab',
    'settings_getar',
    'auth_user',
  ];

  /// Hapus semua data user di perangkat ini (dipakai saat logout / ganti akun).
  static Future<void> hapusDataUser() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in kunciDataUser) {
      await prefs.remove(k);
    }
    await prefs.remove('auth_user_id');
    await prefs.remove('sync_dirty');
  }

  static String tanggalSekarang() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static String tanggalSebelumnya(String tanggal) {
    final parts = tanggal.split('-');
    final date = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    ).subtract(const Duration(days: 1));
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Baca semua progres hari ini: {dzikirId: jumlah}.
  Future<Map<String, int>> bacaProgresHariIni() async {
    final prefs = await SharedPreferences.getInstance();
    final semua = prefs.getString(_kProgres) ?? '{}';
    final Map<String, dynamic> terurai = jsonDecode(semua);
    final hariIni = terurai[tanggalSekarang()] as Map<String, dynamic>? ?? {};
    return hariIni.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  /// Simpan progres dzikir tertentu untuk hari ini.
  Future<void> simpanProgres(String dzikirId, int jumlah) async {
    final prefs = await SharedPreferences.getInstance();
    final semua = prefs.getString(_kProgres) ?? '{}';
    final Map<String, dynamic> terurai = jsonDecode(semua);
    final hariIni =
        Map<String, dynamic>.from(terurai[tanggalSekarang()] ?? {});
    hariIni[dzikirId] = jumlah;
    terurai[tanggalSekarang()] = hariIni;

    final kunci = terurai.keys.toList()..sort();
    if (kunci.length > 30) {
      for (final k in kunci.take(kunci.length - 30)) {
        terurai.remove(k);
      }
    }
    await prefs.setString(_kProgres, jsonEncode(terurai));
  }

  /// Baca progres semua hari (untuk kalender riwayat).
  Future<Map<String, Map<String, int>>> bacaSemuaProgres() async {
    final prefs = await SharedPreferences.getInstance();
    final semua = prefs.getString(_kProgres) ?? '{}';
    final Map<String, dynamic> terurai = jsonDecode(semua);
    final hasil = <String, Map<String, int>>{};
    for (final entry in terurai.entries) {
      if (entry.value is Map) {
        hasil[entry.key] = (entry.value as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toInt()));
      }
    }
    return hasil;
  }

  Future<int> perbaruiStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final hariIni = tanggalSekarang();
    final terakhir = prefs.getString(_kTerakhir);
    var streak = prefs.getInt(_kStreak) ?? 0;

    if (terakhir == hariIni) return streak;

    if (terakhir != null && terakhir == tanggalSebelumnya(hariIni)) {
      streak += 1;
    } else {
      streak = 1;
    }
    await prefs.setInt(_kStreak, streak);
    await prefs.setString(_kTerakhir, hariIni);
    return streak;
  }

  Future<int> bacaStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final hariIni = tanggalSekarang();
    final terakhir = prefs.getString(_kTerakhir);
    if (terakhir == null ||
        (terakhir != hariIni && terakhir != tanggalSebelumnya(hariIni))) {
      return 0;
    }
    return prefs.getInt(_kStreak) ?? 0;
  }

  // ---------- Favorit ----------
  Future<List<String>> bacaFavorit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kFavorit) ?? [];
  }

  Future<void> simpanFavorit(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavorit, ids);
  }

  // ---------- Target harian ----------
  Future<int> bacaTargetHarian() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_kTarget) ?? 100;
  }

  Future<void> simpanTargetHarian(int target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTarget, target);
  }

  // ---------- Target per dzikir ----------
  Future<Map<String, int>> bacaTargetPerDzikir() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTargetPerDzikir) ?? '{}';
    final Map<String, dynamic> terurai = jsonDecode(raw);
    return terurai.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  Future<void> simpanTargetPerDzikir(String dzikirId, int target) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTargetPerDzikir) ?? '{}';
    final Map<String, dynamic> terurai = jsonDecode(raw);
    terurai[dzikirId] = target;
    await prefs.setString(_kTargetPerDzikir, jsonEncode(terurai));
  }

  // ---------- Dzikir kustom ----------
  Future<List<Dzikir>> bacaDzikirKustom() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kDzikirKustom) ?? '[]';
    final List<dynamic> terurai = jsonDecode(raw);
    return terurai.map((e) {
      final Map<String, dynamic> m = e;
      return Dzikir(
        id: m['id'] as String,
        bacaan: m['bacaan'] as String,
        arab: m['arab'] as String? ?? '',
        arti: m['arti'] as String? ?? '',
        sumber: m['sumber'] as String? ?? '',
        kategori: 'kustom',
        target: (m['target'] as num?)?.toInt() ?? 33,
      );
    }).toList();
  }

  Future<void> simpanDzikirKustom(List<Dzikir> dzikir) async {
    final prefs = await SharedPreferences.getInstance();
    final data = dzikir
        .map((d) => {
              'id': d.id,
              'bacaan': d.bacaan,
              'arab': d.arab,
              'arti': d.arti,
              'sumber': d.sumber,
              'target': d.target,
            })
        .toList();
    await prefs.setString(_kDzikirKustom, jsonEncode(data));
  }

  /// Hapus semua data (untuk tombol reset di pengaturan).
  Future<void> resetSemua() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProgres);
    await prefs.remove(_kStreak);
    await prefs.remove(_kTerakhir);
  }
}
