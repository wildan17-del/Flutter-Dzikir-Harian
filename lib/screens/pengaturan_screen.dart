import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/dzikir_provider.dart';
import '../providers/settings_provider.dart';
import '../services/sync_service.dart';
import 'badge_screen.dart';
import 'doa_screen.dart';
import 'dzikir_kustom_screen.dart';
import 'fokus_screen.dart';
import 'notifikasi_screen.dart';
import 'statistik_screen.dart';
import 'tasbih_screen.dart';

/// Pengaturan: semua pengaturan + akses fitur.
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  Future<void> _ubahTarget(BuildContext context) async {
    final provider = context.read<DzikirProvider>();
    final controller = TextEditingController(text: '${provider.targetHarian}');

    final hasil = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Target Dzikir Harian'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Jumlah total dzikir per hari',
            hintText: 'mis. 100',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil != null && hasil > 0 && context.mounted) {
      await provider.setTargetHarian(hasil);
    }
  }

  Future<void> _resetData(BuildContext context) async {
    final provider = context.read<DzikirProvider>();
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset semua data?'),
        content: const Text(
            'Progres dzikir hari ini dan streak akan dihapus. '
            'Favorit tetap disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      await provider.resetSemuaData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data berhasil dihapus')),
        );
      }
    }
  }

  Future<void> _logout(BuildContext context) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Kamu harus login lagi untuk masuk.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  Future<void> _sinkronkan(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Menyinkronkan ke cloud...')),
    );
    final sukses = await SyncService.instance.dorong();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          sukses
              ? 'Data berhasil disinkronkan ke cloud'
              : 'Gagal sinkron. Periksa koneksi internet.',
        ),
      ),
    );
  }

  void _buka(BuildContext context, Widget layar) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => layar));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            children: [
              // ======== FITUR ========
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Fitur',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.teal),
                ),
              ),
              ListTile(
                leading:
                    const Icon(Icons.bar_chart, color: Colors.indigo),
                title: const Text('Statistik'),
                subtitle: const Text('Grafik 7 hari & ringkasan'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const StatistikScreen()),
              ),
              ListTile(
                leading:
                    const Icon(Icons.menu_book, color: Colors.brown),
                title: const Text('Doa Harian'),
                subtitle:
                    const Text('Doa sebelum tidur, makan, dll'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const DoaHarianScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.emoji_events,
                    color: Colors.amber),
                title: const Text('Badge & Pencapaian'),
                subtitle: const Text('Lihat badge yang terbuka'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const BadgeScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.timer, color: Colors.teal),
                title: const Text('Mode Fokus'),
                subtitle: const Text('Timer dzikir terstruktur'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const FokusScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.touch_app, color: Colors.teal),
                title: const Text('Tasbih Digital'),
                subtitle: const Text('Hitung dzikir bebas'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const TasbihScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.notifications,
                    color: Colors.orange),
                title: const Text('Notifikasi & Backup'),
                subtitle: const Text('Pengingat, backup & restore'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _buka(context, const NotifikasiScreen()),
              ),
              ListTile(
                leading: const Icon(Icons.edit_note,
                    color: Colors.purple),
                title: const Text('Dzikir Kustom'),
                subtitle: const Text('Buat rutinitas dzikir sendiri'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    _buka(context, const DzikirKustomScreen()),
              ),

              const Divider(),
              // ======== PROGRES ========
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Progres',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.teal),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.flag, color: Colors.teal),
                title: const Text('Target dzikir harian'),
                subtitle:
                    Text('${provider.targetHarian} dzikir per hari'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _ubahTarget(context),
              ),
              ListTile(
                leading: const Icon(Icons.local_fire_department,
                    color: Colors.orange),
                title: const Text('Streak saat ini'),
                subtitle: Text(
                  provider.streak == 0
                      ? 'Mulai hari pertamamu'
                      : '${provider.streak} hari beruntun',
                ),
              ),

              const Divider(),
              // ======== TAMPILAN ========
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Tampilan',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.teal),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode,
                    color: Colors.indigo),
                title: const Text('Mode gelap'),
                subtitle: const Text('Tema gelap untuk malam hari'),
                value: settings.modeGelap,
                onChanged: (v) => settings.setModeGelap(v),
              ),
              ListTile(
                leading: const Icon(Icons.format_size,
                    color: Colors.brown),
                title: const Text('Ukuran teks Arab'),
                subtitle: Slider(
                  value: settings.ukuranFontArab,
                  min: 18,
                  max: 48,
                  divisions: 6,
                  label: '${settings.ukuranFontArab.round()} px',
                  onChanged: (v) => settings.setUkuranFontArab(v),
                ),
                trailing: Text(
                  '${settings.ukuranFontArab.round()}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration,
                    color: Colors.teal),
                title: const Text('Getaran'),
                subtitle:
                    const Text('Getar saat tap tasbih & counter'),
                value: settings.getarAktif,
                onChanged: (v) => settings.setGetarAktif(v),
              ),

              const Divider(),
              // ======== LAINNYA ========
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Lainnya',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.teal),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cloud_sync, color: Colors.blue),
                title: const Text('Sinkronkan ke cloud'),
                subtitle: const Text('Kirim data terbaru ke Supabase'),
                onTap: () => _sinkronkan(context),
              ),
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Reset semua data'),
                subtitle: const Text('Hapus progres & streak'),
                onTap: () => _resetData(context),
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Keluar'),
                subtitle: Text(
                    'Login sebagai ${context.watch<AuthProvider>().username ?? '-'}'),
                onTap: () => _logout(context),
              ),
              const Divider(),
              const AboutListTile(
                icon: Icon(Icons.info_outline),
                applicationName: 'Dzikir Harian',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Aplikasi doa & dzikir harian.\n'
                    'Dibuat untuk tugas pemrograman mobile.',
                child: Text('Tentang aplikasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
