import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/achievement_provider.dart';
import '../providers/statistik_provider.dart';
import 'kalender_screen.dart';

/// Layar statistik: grafik 7 hari + ringkasan + link kalender.
class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatistikProvider>();
    final ach = context.watch<AchievementProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'Kalender Riwayat',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const KalenderRiwayatScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---------- Kartu ringkasan ----------
              Row(
                children: [
                  Expanded(
                    child: _KartuStat(
                      ikon: Icons.calendar_today,
                      warna: Colors.teal,
                      judul: 'Total Dzikir',
                      nilai: '${ach.totalDzikir}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuStat(
                      ikon: Icons.local_fire_department,
                      warna: Colors.orange,
                      judul: 'Streak',
                      nilai: '${stats.riwayat.isEmpty ? 0 : 0} hari',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _KartuStat(
                      ikon: Icons.check_circle,
                      warna: Colors.green,
                      judul: 'Target Tercapai',
                      nilai: '${ach.targetTercapai}x',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuStat(
                      ikon: Icons.trending_up,
                      warna: Colors.indigo,
                      judul: 'Rata-rata/Hari',
                      nilai: stats.rataRata7Hari.toStringAsFixed(0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ---------- Grafik 7 hari ----------
              const Text(
                '7 Hari Terakhir',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: _GrafikBatang(data: stats.data7Hari),
              ),
              const SizedBox(height: 16),

              // ---------- Info tambahan ----------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoBaris(
                        ikon: Icons.star,
                        label: 'Hari terbanyak',
                        nilai: '${stats.maks7Hari} dzikir',
                      ),
                      const Divider(),
                      _InfoBaris(
                        ikon: Icons.pie_chart,
                        label: 'Hari aktif (7 hari)',
                        nilai:
                            '${(stats.persenAktif7Hari * 100).round()}%',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuStat extends StatelessWidget {
  final IconData ikon;
  final Color warna;
  final String judul;
  final String nilai;

  const _KartuStat({
    required this.ikon,
    required this.warna,
    required this.judul,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: warna, size: 24),
          const SizedBox(height: 8),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          Text(
            judul,
            style: const TextStyle(fontSize: 12, color: Color(0xFF616161)),
          ),
        ],
      ),
    );
  }
}

class _GrafikBatang extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const _GrafikBatang({required this.data});

  @override
  Widget build(BuildContext context) {
    final maks = data.fold<int>(1, (a, d) {
      final t = d['total'] as int;
      return t > a ? t : a;
    });

    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in data)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${d['total']}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: (d['total'] as int) / maks * 100,
                      decoration: BoxDecoration(
                        color: (d['total'] as int) > 0
                            ? Colors.teal
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${d['hari']}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoBaris extends StatelessWidget {
  final IconData ikon;
  final String label;
  final String nilai;

  const _InfoBaris({
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ikon, color: Colors.teal, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        Text(
          nilai,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
