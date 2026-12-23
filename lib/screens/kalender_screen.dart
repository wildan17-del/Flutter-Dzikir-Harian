import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dzikir_provider.dart';
import '../services/local_storage.dart';

/// Kalender riwayat: lihat hari yang terisi dzikir & yang terlewat.
class KalenderRiwayatScreen extends StatefulWidget {
  const KalenderRiwayatScreen({super.key});

  @override
  State<KalenderRiwayatScreen> createState() => _KalenderRiwayatScreenState();
}

class _KalenderRiwayatScreenState extends State<KalenderRiwayatScreen> {
  late DateTime _bulanAktif;
  Map<String, Map<String, int>> _semuaProgres = {};
  int _total30Hari = 0;
  int _hariAktif30Hari = 0;

  @override
  void initState() {
    super.initState();
    _bulanAktif = DateTime.now();
    _muatData();
  }

  Future<void> _muatData() async {
    final storage = LocalStorage();
    final data = await storage.bacaSemuaProgres();
    if (mounted) {
      setState(() {
        _semuaProgres = data;

        // Hitung 30 hari terakhir
        final now = DateTime.now();
        _total30Hari = 0;
        _hariAktif30Hari = 0;
        for (int i = 0; i < 30; i++) {
          final t = now.subtract(Duration(days: i));
          final k = '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
          final progres = data[k];
          if (progres != null && progres.isNotEmpty) {
            final total = progres.values.fold<int>(0, (a, b) => a + b);
            if (total > 0) {
              _hariAktif30Hari++;
              _total30Hari += total;
            }
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Riwayat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _muatData,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---------- Ringkasan 30 hari ----------
              Row(
                children: [
                  Expanded(
                    child: _KartuRingkas(
                      judul: '30 Hari Terakhir',
                      nilai: '$_hariAktif30Hari hari aktif',
                      ikon: Icons.calendar_month,
                      warna: Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KartuRingkas(
                      judul: 'Total Dzikir',
                      nilai: '$_total30Hari',
                      ikon: Icons.trending_up,
                      warna: Colors.indigo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ---------- Navigasi bulan ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () {
                      setState(() {
                        _bulanAktif = DateTime(
                          _bulanAktif.year,
                          _bulanAktif.month - 1,
                        );
                      });
                    },
                  ),
                  Text(
                    _namaBulan(_bulanAktif.month),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () {
                      setState(() {
                        _bulanAktif = DateTime(
                          _bulanAktif.year,
                          _bulanAktif.month + 1,
                        );
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // ---------- Kalender ----------
              Container(
                padding: const EdgeInsets.all(12),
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
                child: _bangunKalender(context, provider),
              ),
              const SizedBox(height: 16),

              // ---------- Legend ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Legend(warna: Colors.green.shade300, teks: 'Dzikir'),
                  const SizedBox(width: 16),
                  _Legend(warna: Colors.grey.shade300, teks: 'Tidak'),
                  const SizedBox(width: 16),
                  _Legend(warna: Colors.teal, teks: 'Hari ini'),
                ],
              ),
              const SizedBox(height: 16),

              // ---------- Detail hari ini ----------
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detail Hari Ini',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (provider.progres.isEmpty)
                        const Text(
                          'Belum ada dzikir hari ini.',
                          style: TextStyle(color: Color(0xFF616161)),
                        )
                      else
                        for (final entry in provider.progres.entries)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle,
                                    size: 16, color: Colors.green),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    provider.cariDzikir(entry.key)?.bacaan ??
                                        entry.key,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                                Text(
                                  '${entry.value}x',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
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

  Widget _bangunKalender(BuildContext context, DzikirProvider provider) {
    final tahun = _bulanAktif.year;
    final bulan = _bulanAktif.month;
    final hariDalamBulan = DateTime(tahun, bulan + 1, 0).day;
    final hariPertama = DateTime(tahun, bulan, 1).weekday; // 1=Sen..7=Min
    final sekarang = DateTime.now();

    // Header hari
    final namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    final cells = <Widget>[];

    // Offset hari pertama
    for (int i = 1; i < hariPertama; i++) {
      cells.add(const SizedBox());
    }

    for (int hari = 1; hari <= hariDalamBulan; hari++) {
      final tanggal = DateTime(tahun, bulan, hari);
      final key =
          '${tanggal.year}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}';
      final progres = _semuaProgres[key];
      final adaDzikir = progres != null &&
          progres.values.any((v) => v > 0);
      final isHariIni = tanggal.year == sekarang.year &&
          tanggal.month == sekarang.month &&
          tanggal.day == sekarang.day;
      final isMasaDepan = tanggal.isAfter(sekarang);

      Color bgColor;
      if (isHariIni) {
        bgColor = Colors.teal;
      } else if (adaDzikir) {
        bgColor = Colors.green.shade300;
      } else if (isMasaDepan) {
        bgColor = Colors.transparent;
      } else {
        bgColor = Colors.grey.shade200;
      }

      cells.add(
        Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '$hari',
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isHariIni ? FontWeight.bold : FontWeight.normal,
                color: isHariIni ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Header hari
        Row(
          children: [
            for (final h in namaHari)
              Expanded(
                child: Center(
                  child: Text(
                    h,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF616161),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        // Grid tanggal
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ],
    );
  }

  String _namaBulan(int bulan) {
    const nama = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return nama[bulan - 1];
  }
}

class _KartuRingkas extends StatelessWidget {
  final String judul;
  final String nilai;
  final IconData ikon;
  final Color warna;

  const _KartuRingkas({
    required this.judul,
    required this.nilai,
    required this.ikon,
    required this.warna,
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
          Icon(ikon, color: warna, size: 22),
          const SizedBox(height: 8),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          Text(
            judul,
            style: const TextStyle(fontSize: 11, color: Color(0xFF616161)),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color warna;
  final String teks;
  const _Legend({required this.warna, required this.teks});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(teks, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
