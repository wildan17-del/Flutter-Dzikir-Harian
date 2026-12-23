import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Backup & restore data aplikasi ke file JSON.
class BackupService {
  /// Export semua data ke JSON string.
  static Future<String> exportData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{
      'exported_at': DateTime.now().toIso8601String(),
      'app': 'dzikir_harian',
      'version': '1.0.0',
      'prefs': <String, dynamic>{},
    };

    // Ambil semua key yang relevan.
    final keys = [
      'progres_harian',
      'streak',
      'tanggal_terakhir',
      'favorit',
      'target_harian',
      'auth_user',
      'settings_dark',
      'settings_font_arab',
      'settings_getar',
      'achievements',
      'total_dzikir',
      'target_tercapai_count',
      'notif_pagi_jam',
      'notif_pagi_menit',
      'notif_petang_jam',
      'notif_petang_menit',
      'notif_pagi_aktif',
      'notif_petang_aktif',
    ];

    for (final k in keys) {
      final value = prefs.get(k);
      if (value != null) {
        (data['prefs'] as Map<String, dynamic>)[k] = value;
      }
    }

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Simpan data ke file, return path file-nya.
  static Future<String> simpanKeFile() async {
    final json = await exportData();
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/dzikir_backup_$timestamp.json');
    await file.writeAsString(json);
    return file.path;
  }

  /// Import data dari JSON string. Return null kalau sukses, pesan error kalau gagal.
  static Future<String?> importData(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      if (data['app'] != 'dzikir_harian') {
        return 'File backup tidak valid';
      }

      final prefs = await SharedPreferences.getInstance();
      final prefsData = data['prefs'] as Map<String, dynamic>;

      for (final entry in prefsData.entries) {
        final value = entry.value;
        if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is List) {
          await prefs.setStringList(entry.key, value.cast<String>());
        }
      }
      return null;
    } catch (e) {
      return 'Gagal membaca file backup: $e';
    }
  }

  /// Baca file backup dari path.
  static Future<String?> bacaFile(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return 'File tidak ditemukan';
      return await file.readAsString();
    } catch (e) {
      return 'Gagal membaca file: $e';
    }
  }
}
