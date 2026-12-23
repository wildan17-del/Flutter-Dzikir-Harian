import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';

/// Tasbih digital: hitung dzikir bebas dengan getar.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int _jumlah = 0;
  final List<int> _riwayat = [];

  void _tap() {
    final settings = context.read<SettingsProvider>();
    setState(() => _jumlah++);

    if (settings.getarAktif) {
      // Getar setiap 10 kali, dan setiap kelipatan 33.
      if (_jumlah % 33 == 0) {
        HapticFeedback.mediumImpact();
      } else if (_jumlah % 10 == 0) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _reset() {
    setState(() {
      if (_jumlah > 0) _riwayat.add(_jumlah);
      _jumlah = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbih Digital'),
        actions: [
          if (_riwayat.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Riwayat',
              onPressed: () => _tampilkanRiwayat(context),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ---------- Jumlah ----------
                Text(
                  '$_jumlah',
                  style: TextStyle(
                    fontSize: 96,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'kali diketuk',
                  style: TextStyle(fontSize: 16, color: Color(0xFF616161)),
                ),
                const SizedBox(height: 32),

                // ---------- Tombol tap besar ----------
                GestureDetector(
                  onTap: _tap,
                  child: Container(
                    width: 200,
                    height: 200,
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
                          blurRadius: 24,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.touch_app, color: Colors.white, size: 52),
                        SizedBox(height: 8),
                        Text(
                          'Tap',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ---------- Info getar ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      settings.getarAktif
                          ? Icons.vibration
                          : Icons.mood_bad,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      settings.getarAktif
                          ? 'Getar aktif — getar tiap 10 & 33 kali'
                          : 'Getar nonaktif',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ---------- Tombol reset ----------
                OutlinedButton.icon(
                  onPressed: _jumlah == 0 ? null : _reset,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _tampilkanRiwayat(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Riwayat Sesi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final j in _riwayat.reversed)
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.teal),
              title: Text('$j kali'),
            ),
        ],
      ),
    );
  }
}
