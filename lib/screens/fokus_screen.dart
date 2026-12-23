import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/dzikir_provider.dart';
import '../providers/settings_provider.dart';

/// Mode Fokus: timer dzikir dengan hitungan otomatis.
class FokusScreen extends StatefulWidget {
  final int durasiMenit;
  const FokusScreen({super.key, this.durasiMenit = 5});

  @override
  State<FokusScreen> createState() => _FokusScreenState();
}

class _FokusScreenState extends State<FokusScreen> {
  late int _sisaDetik;
  late int _durasiAwal;
  Timer? _timer;
  int _hitungan = 0;
  bool _berjalan = false;
  bool _selesai = false;

  @override
  void initState() {
    super.initState();
    _durasiAwal = widget.durasiMenit * 60;
    _sisaDetik = _durasiAwal;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _mulai() {
    setState(() {
      _berjalan = true;
      _selesai = false;
      _hitungan = 0;
      _sisaDetik = _durasiAwal;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        if (_sisaDetik > 0) {
          _sisaDetik--;
        } else {
          t.cancel();
          _berjalan = false;
          _selesai = true;
          HapticFeedback.heavyImpact();
        }
      });
    });
  }

  void _jeda() {
    _timer?.cancel();
    setState(() => _berjalan = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _sisaDetik = _durasiAwal;
      _hitungan = 0;
      _berjalan = false;
      _selesai = false;
    });
  }

  void _tapDzikir() {
    setState(() => _hitungan++);
    final settings = context.read<SettingsProvider>();
    if (settings.getarAktif) {
      if (_hitungan % 33 == 0) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
    // Tambah ke progres harian
    context.read<DzikirProvider>().tambahHitunganDzikirId('fokus_session');
  }

  String _formatWaktu(int detik) {
    final m = detik ~/ 60;
    final s = detik % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final persen = _durasiAwal == 0
        ? 0.0
        : (_durasiAwal - _sisaDetik) / _durasiAwal;

    return Scaffold(
      appBar: AppBar(title: const Text('Mode Fokus')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ---------- Waktu ----------
                Text(
                  _formatWaktu(_sisaDetik),
                  style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                    color: _selesai ? Colors.green : Colors.teal,
                  ),
                ),
                const SizedBox(height: 8),

                // ---------- Progress waktu ----------
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: persen,
                    minHeight: 12,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      _selesai ? Colors.green : Colors.teal,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // ---------- Hitungan dzikir ----------
                if (_berjalan || _hitungan > 0) ...[
                  Text(
                    '$_hitungan',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'dzikir di sesi ini',
                    style: TextStyle(fontSize: 14, color: Color(0xFF616161)),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_selesai)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          '🎉 Waktu habis!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          'Kamu berhasil dzikir $_hitungan kali',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),

                // ---------- Tombol tap dzikir ----------
                if (_berjalan) ...[
                  GestureDetector(
                    onTap: _tapDzikir,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.teal.withValues(alpha: 0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.touch_app,
                              color: Colors.white, size: 40),
                          SizedBox(height: 4),
                          Text(
                            'Dzikir',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // ---------- Tombol kontrol ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!_berjalan && !_selesai)
                      FilledButton.icon(
                        onPressed: _mulai,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Mulai Fokus'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                        ),
                      )
                    else if (_berjalan) ...[
                      OutlinedButton.icon(
                        onPressed: _jeda,
                        icon: const Icon(Icons.pause),
                        label: const Text('Jeda'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.stop),
                        label: const Text('Berhenti'),
                      ),
                    ] else
                      FilledButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.replay),
                        label: const Text('Ulangi'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // ---------- Pilihan durasi ----------
                if (!_berjalan)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final menit in [3, 5, 10, 15])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            label: Text('$menit m'),
                            selected: widget.durasiMenit == menit,
                            onSelected: (_) {
                              _reset();
                              setState(() {
                                _durasiAwal = menit * 60;
                                _sisaDetik = _durasiAwal;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
