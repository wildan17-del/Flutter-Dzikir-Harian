import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/backup_service.dart';
import 'package:file_picker/file_picker.dart';

/// Layar pengaturan notifikasi + backup/restore.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  bool _pagiAktif = true;
  int _jamPagi = 6;
  final int _menitPagi = 0;
  bool _petangAktif = true;
  int _jamPetang = 17;
  final int _menitPetang = 0;
  bool _sholatAktif = true;
  int _jamSholat = 13;
  final int _menitSholat = 0;

  @override
  void initState() {
    super.initState();
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    // Default values, bisa di-load dari SharedPreferences nanti
    setState(() {});
  }

  Future<void> _simpanDanJadwalkan() async {
    await NotificationService.mintaIzin();
    await NotificationService.jadwalkanPengingat(
      pagiAktif: _pagiAktif,
      jamPagi: _jamPagi,
      menitPagi: _menitPagi,
      petangAktif: _petangAktif,
      jamPetang: _jamPetang,
      menitPetang: _menitPetang,
      sholatAktif: _sholatAktif,
      jamSholat: _jamSholat,
      menitSholat: _menitSholat,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengingat berhasil dijadwalkan')),
      );
    }
  }

  Future<void> _batalkanSemua() async {
    await NotificationService.batalkanSemua();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua pengingat dibatalkan')),
      );
    }
  }

  Future<void> _backup() async {
    try {
      final path = await BackupService.simpanKeFile();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Backup Berhasil'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('File backup tersimpan di:'),
                const SizedBox(height: 8),
                Text(
                  path,
                  style: const TextStyle(
                      fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup gagal: $e')),
        );
      }
    }
  }

  Future<void> _restore() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.isEmpty) return;

    final path = result.files.first.path;
    if (path == null) return;

    final json = await BackupService.bacaFile(path);
    if (json == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membaca file')),
        );
      }
      return;
    }

    final error = await BackupService.importData(json);
    if (mounted) {
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Restore berhasil! Restart aplikasi.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi & Backup')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---------- Pengingat Pagi ----------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.wb_sunny, color: Colors.orange),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Pengingat Dzikir Pagi',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Switch(
                            value: _pagiAktif,
                            onChanged: (v) =>
                                setState(() => _pagiAktif = v),
                          ),
                        ],
                      ),
                      if (_pagiAktif) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => setState(() {
                                if (_jamPagi > 0) _jamPagi--;
                              }),
                            ),
                            Text(
                              '${_jamPagi.toString().padLeft(2, '0')}:${_menitPagi.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => setState(() {
                                if (_jamPagi < 23) _jamPagi++;
                              }),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---------- Pengingat Petang ----------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.nights_stay,
                              color: Colors.indigo),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Pengingat Dzikir Petang',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Switch(
                            value: _petangAktif,
                            onChanged: (v) =>
                                setState(() => _petangAktif = v),
                          ),
                        ],
                      ),
                      if (_petangAktif) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => setState(() {
                                if (_jamPetang > 0) _jamPetang--;
                              }),
                            ),
                            Text(
                              '${_jamPetang.toString().padLeft(2, '0')}:${_menitPetang.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => setState(() {
                                if (_jamPetang < 23) _jamPetang++;
                              }),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---------- Pengingat Sesudah Sholat ----------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.mosque, color: Colors.teal),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Pengingat Sesudah Sholat',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Switch(
                            value: _sholatAktif,
                            onChanged: (v) =>
                                setState(() => _sholatAktif = v),
                          ),
                        ],
                      ),
                      if (_sholatAktif) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () => setState(() {
                                if (_jamSholat > 0) _jamSholat--;
                              }),
                            ),
                            Text(
                              '${_jamSholat.toString().padLeft(2, '0')}:${_menitSholat.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () => setState(() {
                                if (_jamSholat < 23) _jamSholat++;
                              }),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Tombol jadwalkan ----------
              FilledButton.icon(
                onPressed: _simpanDanJadwalkan,
                icon: const Icon(Icons.alarm),
                label: const Text('Simpan & Aktifkan Pengingat'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _batalkanSemua,
                icon: const Icon(Icons.alarm_off),
                label: const Text('Batalkan Semua Pengingat'),
              ),

              const Divider(height: 32),

              // ---------- Backup & Restore ----------
              const Text(
                'Backup & Restore',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Simpan atau pulihkan data aplikasi (progres, streak, favorit, badge, pengaturan).',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _backup,
                      icon: const Icon(Icons.save),
                      label: const Text('Backup'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _restore,
                      icon: const Icon(Icons.upload),
                      label: const Text('Restore'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
