import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dzikir.dart';
import '../providers/dzikir_provider.dart';
import 'counter_screen.dart';

/// Layar dzikir kustom: buat & kelola rutinitas dzikir sendiri.
class DzikirKustomScreen extends StatefulWidget {
  const DzikirKustomScreen({super.key});

  @override
  State<DzikirKustomScreen> createState() => _DzikirKustomScreenState();
}

class _DzikirKustomScreenState extends State<DzikirKustomScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final daftar = provider.dzikirKustom;

    return Scaffold(
      appBar: AppBar(title: const Text('Dzikir Kustom')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tambahDzikir(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: daftar.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.edit_note,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Belum ada dzikir kustom',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF616161),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap + untuk buat rutinitasmu sendiri',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: daftar.length,
                  itemBuilder: (context, i) {
                    final d = daftar[i];
                    final jumlah = provider.progresDzikir(d.id);
                    final target = provider.targetDzikir(d);
                    final selesai = jumlah >= target;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: selesai
                              ? Colors.green.shade50
                              : Colors.teal.shade50,
                          child: Icon(
                            selesai
                                ? Icons.check_circle
                                : Icons.edit_note,
                            color: selesai
                                ? Colors.green
                                : Colors.teal,
                          ),
                        ),
                        title: Text(
                          d.bacaan,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          d.arti.isNotEmpty
                              ? '${d.arti} • $jumlah/$target'
                              : '$jumlah/$target',
                          style: const TextStyle(fontSize: 13),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_arrow),
                              tooltip: 'Hitung',
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CounterScreen(dzikir: d),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              tooltip: 'Hapus',
                              onPressed: () =>
                                  _hapusDzikir(context, d),
                            ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CounterScreen(dzikir: d),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Future<void> _tambahDzikir(BuildContext context) async {
    final bacaanCtrl = TextEditingController();
    final arabCtrl = TextEditingController();
    final artiCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');

    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Dzikir Kustom'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: bacaanCtrl,
                decoration: const InputDecoration(
                  labelText: 'Bacaan (latin) *',
                  hintText: 'mis. Subhanallah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: arabCtrl,
                decoration: const InputDecoration(
                  labelText: 'Teks Arab (opsional)',
                  hintText: 'سُبْحَانَ اللَّهِ',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: artiCtrl,
                decoration: const InputDecoration(
                  labelText: 'Arti (opsional)',
                  hintText: 'Maha Suci Allah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target pengulangan',
                  hintText: 'mis. 33',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil == true && context.mounted) {
      final bacaan = bacaanCtrl.text.trim();
      if (bacaan.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bacaan wajib diisi')),
        );
        return;
      }
      await context.read<DzikirProvider>().tambahDzikirKustom(
            bacaan: bacaan,
            arab: arabCtrl.text.trim(),
            arti: artiCtrl.text.trim(),
            target: int.tryParse(targetCtrl.text) ?? 33,
          );
    }
  }

  Future<void> _hapusDzikir(BuildContext context, Dzikir d) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dzikir ini?'),
        content: Text('"${d.bacaan}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      await context.read<DzikirProvider>().hapusDzikirKustom(d.id);
    }
  }
}
