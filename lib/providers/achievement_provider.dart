import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/badge.dart';
import '../services/sync_service.dart';

/// Provider achievement/badge + statistik total.
class AchievementProvider extends ChangeNotifier {
  List<String> _unlocked = [];
  int _totalDzikir = 0;
  int _targetTercapai = 0;
  bool _siap = false;

  List<String> get unlocked => _unlocked;
  int get totalDzikir => _totalDzikir;
  int get targetTercapai => _targetTercapai;
  bool get siap => _siap;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _unlocked = prefs.getStringList('achievements') ?? [];
    _totalDzikir = prefs.getInt('total_dzikir') ?? 0;
    _targetTercapai = prefs.getInt('target_tercapai_count') ?? 0;
    _siap = true;
    notifyListeners();
  }

  /// Tambah total dzikir & cek badge baru.
  Future<void> tambahTotal(int jumlah) async {
    _totalDzikir += jumlah;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_dzikir', _totalDzikir);
    await _cekBadge();
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Tambah hitungan target tercapai.
  Future<void> tambahTargetTercapai() async {
    _targetTercapai++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('target_tercapai_count', _targetTercapai);
    await _cekBadge();
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> _cekBadge() async {
    final prefs = await SharedPreferences.getInstance();

    for (final b in daftarBadge) {
      if (_unlocked.contains(b.id)) continue;

      bool tercapai = false;
      switch (b.tipe) {
        case 'streak':
          final streak = prefs.getInt('streak') ?? 0;
          tercapai = streak >= b.nilai;
          break;
        case 'total':
          tercapai = _totalDzikir >= b.nilai;
          break;
        case 'target':
          tercapai = _targetTercapai >= b.nilai;
          break;
      }

      if (tercapai) {
        _unlocked.add(b.id);
        await prefs.setStringList('achievements', _unlocked);
      }
    }
  }

  /// Badge terbuka berdasarkan id.
  bool isUnlocked(String id) => _unlocked.contains(id);

  /// Badge terbuka (model lengkap).
  List<Badge> get badgesTerbuka =>
      daftarBadge.where((b) => _unlocked.contains(b.id)).toList();

  /// Badge belum terbuka.
  List<Badge> get badgesTerkunci =>
      daftarBadge.where((b) => !_unlocked.contains(b.id)).toList();
}
