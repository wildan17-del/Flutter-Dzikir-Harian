import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/dzikir.dart';
import '../providers/dzikir_provider.dart';
import '../providers/settings_provider.dart';

/// Layar inti: penghitung dzikir.
/// Ketuk di mana saja untuk menghitung, undo, auto-advance, edit target.
class CounterScreen extends StatefulWidget {
  final Dzikir dzikir;
  const CounterScreen({super.key, required this.dzikir});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  bool _sudahGetar = false;

  Dzikir get _dzikir => widget.dzikir;

  int _target() {
    final provider = context.read<DzikirProvider>();
    return provider.targetDzikir(_dzikir);
  }

  Future<void> _tap() async {
    final provider = context.read<DzikirProvider>();
    final settings = context.read<SettingsProvider>();
    final target = _target();
    final sebelum = provider.progresDzikir(_dzikir.id);

    await provider.tambahHitungan(_dzikir);

    final sesudah = provider.progresDzikir(_dzikir.id);

    // Getar saat capai target
    if (sebelum < target && sesudah >= target && !_sudahGetar) {
      _sudahGetar = true;
      if (settings.getarAktif) await HapticFeedback.mediumImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Alhamdulillah! ${_dzikir.bacaan} ${target}x tercapai'),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (settings.getarAktif) await HapticFeedback.lightImpact();
    }

    // Auto-advance ke bacaan berikutnya setelah target tercapai
    if (sesudah >= target) {
      _lanjutBerikutnya();
    }
  }

  void _lanjutBerikutnya() {
    final daftar = _daftarSeKategori();
    final idx = daftar.indexWhere((d) => d.id == _dzikir.id);

    if (idx >= 0 && idx < daftar.length - 1) {
      final berikutnya = daftar[idx + 1];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CounterScreen(dzikir: berikutnya),
        ),
      );
    }
    // Kalau sudah yang terakhir, tetap di layar ini
  }

  List<Dzikir> _daftarSeKategori() {
    final semua = context.read<DzikirProvider>().semuaDzikir;
    return semua.where((d) => d.kategori == _dzikir.kategori).toList();
  }

  Future<void> _undo() async {
    final provider = context.read<DzikirProvider>();
    final settings = context.read<SettingsProvider>();
    await provider.undo();
    _sudahGetar = false;
    if (settings.getarAktif) await HapticFeedback.lightImpact();
  }

  Future<void> _reset() async {
    final provider = context.read<DzikirProvider>();
    await provider.resetDzikir(_dzikir.id);
    _sudahGetar = false;
  }

  Future<void> _editTarget() async {
    final provider = context.read<DzikirProvider>();
    final controller =
        TextEditingController(text: '${provider.targetDzikir(_dzikir)}');

    final hasil = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Target Bacaan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Jumlah pengulangan',
                hintText: 'mis. 33, 100',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final t in [33, 100])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ActionChip(
                      label: Text('$t'),
                      onPressed: () {
                        controller.text = '$t';
                      },
                    ),
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(controller.text)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil != null && hasil > 0 && context.mounted) {
      await provider.setTargetDzikir(_dzikir.id, hasil);
      _sudahGetar = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final jumlah = provider.progresDzikir(_dzikir.id);
    final target = provider.targetDzikir(_dzikir);
    final selesai = jumlah >= target;
    final persen = target == 0 ? 0.0 : (jumlah / target).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Penghitung Dzikir'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: 'Ubah target',
            onPressed: _editTarget,
          ),
          // Tombol undo
          IconButton(
            icon: const Icon(Icons.undo),
            tooltip: 'Undo',
            onPressed: provider.bisaUndo ? _undo : null,
          ),
        ],
      ),
      // Tap di mana saja untuk menghitung
      body: GestureDetector(
        onTap: _tap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // ---------- Teks Arab, latin, arti, sumber ----------
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          if (_dzikir.arab.isNotEmpty)
                            Text(
                              _dzikir.arab,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.8,
                              ),
                            ),
                          if (_dzikir.arab.isNotEmpty)
                            const SizedBox(height: 12),
                          Text(
                            _dzikir.bacaan,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          if (_dzikir.arti.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              _dzikir.arti,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF424242),
                              ),
                            ),
                          ],
                          if (_dzikir.sumber.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _dzikir.sumber,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.teal.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ---------- Angka hitungan (animasi) ----------
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: jumlah.toDouble()),
                    builder: (_, value, _) => Text(
                      '${value.round()}',
                      style: TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.bold,
                        color: selesai
                            ? const Color(0xFFD4AF37)
                            : Colors.teal,
                      ),
                    ),
                  ),
                  Text(
                    'dari $target',
                    style: const TextStyle(
                        fontSize: 16, color: Color(0xFF616161)),
                  ),
                  const SizedBox(height: 12),

                  // ---------- Progress bar (animasi) ----------
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      tween: Tween(begin: 0, end: persen),
                      builder: (_, value, _) =>
                          LinearProgressIndicator(
                        value: value,
                        minHeight: 14,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                          selesai
                              ? const Color(0xFFD4AF37)
                              : Colors.teal,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (selesai)
                    // ---------- Perayaan kecil ----------
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.elasticOut,
                      tween: Tween(begin: 0.8, end: 1.0),
                      builder: (_, value, _) => Transform.scale(
                        scale: value,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🎉', style: TextStyle(fontSize: 18)),
                              SizedBox(width: 8),
                              Text(
                                'Alhamdulillah! Target tercapai',
                                style: TextStyle(
                                  color: Color(0xFFB8860B),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      'Tap di mana saja untuk menghitung',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),

                  const Spacer(),

                  // ---------- Indikator undo ----------
                  if (provider.bisaUndo)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.undo,
                              size: 16, color: Colors.grey.shade500),
                          const SizedBox(width: 6),
                          Text(
                            'Tap tombol undo di atas untuk batalkan',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ---------- Tombol kontrol ----------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: jumlah == 0 ? null : _reset,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Ulangi'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.icon(
                        onPressed:
                            provider.bisaUndo ? _undo : null,
                        icon: const Icon(Icons.undo),
                        label: const Text('Undo'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
