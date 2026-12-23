import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dzikir_data.dart';
import '../data/kutipan_data.dart';
import '../models/dzikir.dart';
import '../providers/dzikir_provider.dart';
import '../widgets/dzikir_card.dart';
import '../widgets/islamic_ornament.dart';
import 'counter_screen.dart';
import 'doa_screen.dart';
import 'fokus_screen.dart';
import 'kategori_screen.dart';
import 'pengaturan_screen.dart';
import 'statistik_screen.dart';
import 'tasbih_screen.dart';

/// Beranda: sapaan waktu, progres, kutipan, grid kategori, favorit.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _sapaan(int jam) {
    if (jam >= 4 && jam < 11) return 'Selamat pagi';
    if (jam >= 11 && jam < 15) return 'Selamat siang';
    if (jam >= 15 && jam < 19) return 'Selamat petang';
    return 'Selamat malam';
  }

  (List<Color>, String) _temaWaktu(int jam) {
    if (jam >= 4 && jam < 11) {
      // Pagi: kuning hangat ke oranye
      return (
        [const Color(0xFFF9A825), const Color(0xFFFF8F00)],
        'wb_sunny',
      );
    }
    if (jam >= 11 && jam < 15) {
      // Siang: biru cerah
      return (
        [const Color(0xFF0288D1), const Color(0xFF26C6DA)],
        'wb_sunny',
      );
    }
    if (jam >= 15 && jam < 19) {
      // Petang: ungu ke jingga
      return (
        [const Color(0xFF6A1B9A), const Color(0xFFEF6C00)],
        'nights_stay',
      );
    }
    // Malam: biru tua ke indigo
    return (
      [const Color(0xFF1A237E), const Color(0xFF283593)],
      'nights_stay',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final persen = provider.targetHarian == 0
        ? 0.0
        : (provider.totalHariIni / provider.targetHarian).clamp(0.0, 1.0);
    final favorit = provider.dzikirFavorit;
    final kategoriAktif = kategoriWaktuSekarang();
    final jam = DateTime.now().hour;
    final (warnaGradasi, ikonWaktu) = _temaWaktu(jam);
    final sapaan = _sapaan(jam);
    final kutipan = kutipanHariIni();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dzikir Harian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Pengaturan',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PengaturanScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // ---------- Header sapaan waktu ----------
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: warnaGradasi,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: warnaGradasi[0].withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: IslamicOrnament(
                  warna: Colors.white,
                  opasitas: 0.12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sapaan
                      Row(
                        children: [
                          Icon(ikonWaktu == 'wb_sunny'
                              ? Icons.wb_sunny
                              : Icons.nights_stay,
                              color: Colors.white, size: 30),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              sapaan,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Semoga harimu penuh keberkahan',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Streak
                      Row(
                        children: [
                          const Icon(Icons.local_fire_department,
                              color: Colors.orangeAccent, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            provider.streak == 0
                                ? 'Mulai hari pertamamu'
                                : '${provider.streak} hari beruntun',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Angka progres (animasi)
                      TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        tween: Tween(
                            begin: 0,
                            end: provider.totalHariIni.toDouble()),
                        builder: (_, value, _) => Text(
                          '${value.round()} / ${provider.targetHarian}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Progress bar animasi
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0, end: persen),
                          builder: (_, value, _) =>
                              LinearProgressIndicator(
                            value: value,
                            minHeight: 10,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation(
                                Color(0xFFFFD54F)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Target dzikir harian',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------- Kutipan harian ----------
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                  ),
                ),
                child: IslamicOrnament(
                  warna: const Color(0xFFD4AF37),
                  opasitas: 0.07,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.format_quote,
                              color: Color(0xFFD4AF37), size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Kutipan Hari Ini',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        kutipan.teks,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '— ${kutipan.sumber}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Tombol Lanjutkan ----------
              if (provider.dzikirBelumSelesai != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FilledButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CounterScreen(
                            dzikir: provider.dzikirBelumSelesai!),
                      ),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(
                      'Lanjutkan ${provider.dzikirBelumSelesai!.bacaan} '
                      '(${provider.progresBelumSelesai}/'
                      '${provider.targetDzikir(provider.dzikirBelumSelesai!)})',
                      style: const TextStyle(fontSize: 15),
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.orange.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],

              // Tombol mulai dzikir sesuai waktu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          KategoriScreen(kategori: kategoriAktif),
                    ),
                  ),
                  icon: Icon(pagi(jam) ? Icons.wb_sunny : Icons.nights_stay),
                  label: Text(
                    pagi(jam)
                        ? 'Mulai Dzikir Pagi'
                        : 'Mulai Dzikir Petang',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ---------- Akses cepat fitur ----------
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final a in [
                      (Icons.bar_chart, Colors.indigo, 'Statistik'),
                      (Icons.menu_book, Colors.brown, 'Doa'),
                      (Icons.timer, Colors.teal, 'Fokus'),
                      (Icons.touch_app, Colors.green, 'Tasbih'),
                    ])
                      ...[
                        Expanded(
                          child: _AksesCepat(
                            ikon: a.$1,
                            warna: a.$2,
                            label: a.$3,
                            onTap: () => _bukaFitur(context, a.$3),
                          ),
                        ),
                        if (a != (Icons.touch_app, Colors.green, 'Tasbih'))
                          const SizedBox(width: 8),
                      ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---------- Grid kategori ----------
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Kategori Dzikir',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                childAspectRatio: 1.55,
                children: [
                  for (final k in daftarKategori)
                    _KategoriTile(kategori: k),
                ],
              ),

              // ---------- Favorit ----------
              if (favorit.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Favorit Saya',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 4),
                for (final d in favorit)
                  DzikirCard(
                    dzikir: d,
                    onTap: () => _bukaKategori(context, d.kategori),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool pagi(int jam) => jam >= 4 && jam < 15;

  void _bukaFitur(BuildContext context, String nama) {
    Widget layar;
    switch (nama) {
      case 'Statistik':
        layar = const StatistikScreen();
      case 'Doa':
        layar = const DoaHarianScreen();
      case 'Fokus':
        layar = const FokusScreen();
      default:
        layar = const TasbihScreen();
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => layar));
  }

  void _bukaKategori(BuildContext context, String kategori) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KategoriScreen(kategori: kategori),
      ),
    );
  }
}

/// Tile kategori dengan warna khas, progress bar, dan centang emas.
class _KategoriTile extends StatelessWidget {
  final Kategori kategori;
  const _KategoriTile({required this.kategori});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final dzikirList = dzikirPerKategori(kategori.id);
    final selesaiCount = dzikirList.where((d) {
      return provider.progresDzikir(d.id) >= provider.targetDzikir(d);
    }).length;
    final total = dzikirList.length;
    final persen = total == 0 ? 0.0 : selesaiCount / total;
    final semuaSelesai = total > 0 && selesaiCount >= total;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => KategoriScreen(kategori: kategori.id),
          ),
        ),
        child: IslamicOrnament(
          warna: kategori.warna,
          opasitas: 0.06,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: kategori.warnaMuda,
                      child: Icon(
                        _ikon(kategori.ikon),
                        color: kategori.warna,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        kategori.nama,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (semuaSelesai)
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8E1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFD4AF37),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Color(0xFFD4AF37),
                          size: 16,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: persen),
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 7,
                      backgroundColor: kategori.warnaMuda,
                      valueColor: AlwaysStoppedAnimation(
                        semuaSelesai
                            ? const Color(0xFFD4AF37)
                            : kategori.warna,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$selesaiCount dari $total bacaan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: semuaSelesai
                        ? const Color(0xFFB8860B)
                        : kategori.warna,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _ikon(String nama) {
    switch (nama) {
      case 'wb_sunny':
        return Icons.wb_sunny;
      case 'nights_stay':
        return Icons.nights_stay;
      case 'mosque':
        return Icons.mosque;
      case 'favorite':
        return Icons.favorite;
      default:
        return Icons.edit;
    }
  }
}

class _AksesCepat extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String label;
  final VoidCallback onTap;

  const _AksesCepat({
    required this.ikon,
    required this.warna,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: warna.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: warna.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(ikon, color: warna, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: warna,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
