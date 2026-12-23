import 'package:flutter/foundation.dart';

import '../data/dzikir_data.dart';
import '../models/dzikir.dart';
import '../services/local_storage.dart';
import '../services/sync_service.dart';

/// State management aplikasi: progres harian, streak, favorit, target.
class DzikirProvider extends ChangeNotifier {
  final LocalStorage _storage = LocalStorage();

  Map<String, int> _progres = {};
  int _streak = 0;
  int _targetHarian = 100;
  List<String> _favorit = [];
  Map<String, int> _targetPerDzikir = {};
  List<Dzikir> _dzikirKustom = [];
  bool _siap = false;

  // Undo history: stack of {id, jumlahSebelum}
  final List<Map<String, dynamic>> _undoStack = [];

  bool get siap => _siap;
  Map<String, int> get progres => _progres;
  int get streak => _streak;
  int get targetHarian => _targetHarian;
  List<String> get favorit => _favorit;
  Map<String, int> get targetPerDzikir => _targetPerDzikir;
  List<Dzikir> get dzikirKustom => _dzikirKustom;
  bool get bisaUndo => _undoStack.isNotEmpty;

  int get totalHariIni => _progres.values.fold(0, (a, b) => a + b);

  /// Target untuk dzikir tertentu (custom > default).
  int targetDzikir(Dzikir d) => _targetPerDzikir[d.id] ?? d.target;

  int progresDzikir(String id) => _progres[id] ?? 0;

  bool isFavorit(String id) => _favorit.contains(id);

  /// Semua dzikir (bawaan + kustom).
  List<Dzikir> get semuaDzikir => [...daftarDzikir, ..._dzikirKustom];

  /// Cari dzikir by id dari mana saja.
  Dzikir? cariDzikir(String id) {
    for (final d in semuaDzikir) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Dzikir favorit (model lengkap).
  List<Dzikir> get dzikirFavorit =>
      semuaDzikir.where((d) => _favorit.contains(d.id)).toList();

  /// Dzikir terakhir yang belum selesai (untuk tombol "Lanjutkan").
  Dzikir? get dzikirBelumSelesai {
    // Cari di kategori waktu sekarang dulu
    final waktu = DateTime.now().hour;
    final kategoriAktif = (waktu >= 15 && waktu < 19) ? 'petang' : 'pagi';
    final daftar = dzikirPerKategori(kategoriAktif);

    for (final d in daftar) {
      if (_progres[d.id] != null && _progres[d.id]! < targetDzikir(d)) {
        return d;
      }
    }
    // Kalau tidak ada, cari di semua kategori
    for (final d in semuaDzikir) {
      if (_progres[d.id] != null && _progres[d.id]! < targetDzikir(d)) {
        return d;
      }
    }
    return null;
  }

  /// Progres dzikir terakhir yang belum selesai.
  int get progresBelumSelesai {
    final d = dzikirBelumSelesai;
    if (d == null) return 0;
    return _progres[d.id] ?? 0;
  }

  Future<void> muat() async {
    _progres = await _storage.bacaProgresHariIni();
    _streak = await _storage.bacaStreak();
    _targetHarian = await _storage.bacaTargetHarian();
    _favorit = await _storage.bacaFavorit();
    _targetPerDzikir = await _storage.bacaTargetPerDzikir();
    _dzikirKustom = await _storage.bacaDzikirKustom();
    _undoStack.clear();
    _siap = true;
    notifyListeners();
  }

  Future<void> tambahHitungan(Dzikir dzikir) async {
    final id = dzikir.id;
    final sebelum = _progres[id] ?? 0;
    _progres[id] = sebelum + 1;
    _undoStack.add({'id': id, 'jumlah': sebelum});
    _streak = await _storage.perbaruiStreak();
    await _storage.simpanProgres(id, _progres[id]!);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Tambah hitungan by ID (untuk mode fokus).
  Future<void> tambahHitunganDzikirId(String id) async {
    final sebelum = _progres[id] ?? 0;
    _progres[id] = sebelum + 1;
    _undoStack.add({'id': id, 'jumlah': sebelum});
    _streak = await _storage.perbaruiStreak();
    await _storage.simpanProgres(id, _progres[id]!);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Undo hitungan terakhir.
  Future<void> undo() async {
    if (_undoStack.isEmpty) return;
    final terakhir = _undoStack.removeLast();
    final id = terakhir['id'] as String;
    final jumlah = terakhir['jumlah'] as int;

    if (jumlah == 0) {
      _progres.remove(id);
      await _storage.simpanProgres(id, 0);
    } else {
      _progres[id] = jumlah;
      await _storage.simpanProgres(id, jumlah);
    }
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> resetDzikir(String id) async {
    _progres.remove(id);
    await _storage.simpanProgres(id, 0);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> toggleFavorit(String id) async {
    if (_favorit.contains(id)) {
      _favorit.remove(id);
    } else {
      _favorit.add(id);
    }
    await _storage.simpanFavorit(_favorit);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> setTargetHarian(int target) async {
    _targetHarian = target;
    await _storage.simpanTargetHarian(target);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Set target untuk satu dzikir.
  Future<void> setTargetDzikir(String dzikirId, int target) async {
    _targetPerDzikir[dzikirId] = target;
    await _storage.simpanTargetPerDzikir(dzikirId, target);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Tambah dzikir kustom.
  Future<void> tambahDzikirKustom({
    required String bacaan,
    String arab = '',
    String arti = '',
    String sumber = '',
    int target = 33,
  }) async {
    final id = 'kustom_${DateTime.now().millisecondsSinceEpoch}';
    final dzikir = Dzikir(
      id: id,
      bacaan: bacaan,
      arab: arab,
      arti: arti,
      sumber: sumber,
      kategori: 'kustom',
      target: target,
    );
    _dzikirKustom.add(dzikir);
    await _storage.simpanDzikirKustom(_dzikirKustom);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  /// Hapus dzikir kustom.
  Future<void> hapusDzikirKustom(String id) async {
    _dzikirKustom.removeWhere((d) => d.id == id);
    _favorit.remove(id);
    await _storage.simpanDzikirKustom(_dzikirKustom);
    await _storage.simpanFavorit(_favorit);
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }

  Future<void> resetSemuaData() async {
    await _storage.resetSemua();
    _progres = {};
    _streak = 0;
    _undoStack.clear();
    SyncService.instance.jadwalkanDorong();
    notifyListeners();
  }
}
