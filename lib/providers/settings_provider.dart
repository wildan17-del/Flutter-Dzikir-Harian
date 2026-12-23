import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/sync_service.dart';

/// Pengaturan aplikasi: mode gelap, ukuran font Arab.
class SettingsProvider extends ChangeNotifier {
  bool _modeGelap = false;
  double _ukuranFontArab = 28;
  bool _getarAktif = true;

  bool get modeGelap => _modeGelap;
  double get ukuranFontArab => _ukuranFontArab;
  bool get getarAktif => _getarAktif;

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _modeGelap = prefs.getBool('settings_dark') ?? false;
    _ukuranFontArab = prefs.getDouble('settings_font_arab') ?? 28;
    _getarAktif = prefs.getBool('settings_getar') ?? true;
    notifyListeners();
  }

  Future<void> setModeGelap(bool nilai) async {
    _modeGelap = nilai;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_dark', nilai);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> setUkuranFontArab(double nilai) async {
    _ukuranFontArab = nilai;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('settings_font_arab', nilai);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> setGetarAktif(bool nilai) async {
    _getarAktif = nilai;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('settings_getar', nilai);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }
}
