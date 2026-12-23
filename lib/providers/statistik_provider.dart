import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider statistik: riwayat progres harian untuk grafik.
class StatistikProvider extends ChangeNotifier {
  Map<String, int> _riwayat = {}; // tanggal -> total dzikir hari itu
  bool _siap = false;

  Map<String, int> get riwayat => _riwayat;
  bool get siap => _siap;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('progres_harian') ?? '{}';
    final Map<String, dynamic> terurai = _safeDecode(raw);

    _riwayat = {};
    for (final entry in terurai.entries) {
      if (entry.value is Map) {
        final total = (entry.value as Map<String, dynamic>)
            .values
            .fold<int>(0, (a, b) => a + (b as num).toInt());
        _riwayat[entry.key] = total;
      }
    }
    _siap = true;
    notifyListeners();
  }

  /// Total dzikir 7 hari terakhir.
  int get total7Hari {
    final now = DateTime.now();
    int total = 0;
    for (int i = 0; i < 7; i++) {
      final t = now.subtract(Duration(days: i));
      final key = '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
      total += _riwayat[key] ?? 0;
    }
    return total;
  }

  /// Data 7 hari terakhir untuk grafik: [{tanggal, hari, total}]
  List<Map<String, dynamic>> get data7Hari {
    final now = DateTime.now();
    final hariNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final hasil = <Map<String, dynamic>>[];

    for (int i = 6; i >= 0; i--) {
      final t = now.subtract(Duration(days: i));
      final key = '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
      hasil.add({
        'tanggal': key,
        'hari': hariNames[t.weekday % 7],
        'total': _riwayat[key] ?? 0,
      });
    }
    return hasil;
  }

  /// Rata-rata dzikir per hari (7 hari terakhir yang punya data).
  double get rataRata7Hari {
    final data = data7Hari;
    final adaData = data.where((d) => (d['total'] as int) > 0).toList();
    if (adaData.isEmpty) return 0;
    final total = adaData.fold<int>(0, (a, d) => a + (d['total'] as int));
    return total / adaData.length;
  }

  /// Hari terbanyak dzikir dalam 7 hari terakhir.
  int get maks7Hari {
    final data = data7Hari;
    if (data.isEmpty) return 0;
    return data.fold<int>(0, (a, d) {
      final t = d['total'] as int;
      return t > a ? t : a;
    });
  }

  /// Persentase hari aktif (punya dzikir) dari 7 hari terakhir.
  double get persenAktif7Hari {
    final data = data7Hari;
    final aktif = data.where((d) => (d['total'] as int) > 0).length;
    return aktif / 7;
  }

  Map<String, dynamic> _safeDecode(String raw) {
    try {
      final hasil = jsonDecode(raw);
      if (hasil is Map<String, dynamic>) return hasil;
      return {};
    } catch (_) {
      return {};
    }
  }
}
