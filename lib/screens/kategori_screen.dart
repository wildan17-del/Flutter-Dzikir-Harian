import 'package:flutter/material.dart';

import '../data/dzikir_data.dart';
import '../models/dzikir.dart';
import '../widgets/dzikir_card.dart';
import 'counter_screen.dart';

/// Daftar dzikir dalam satu kategori.
class KategoriScreen extends StatelessWidget {
  final String kategori;
  const KategoriScreen({super.key, required this.kategori});

  @override
  Widget build(BuildContext context) {
    final k = daftarKategori.firstWhere((x) => x.id == kategori);
    final dzikirList = dzikirPerKategori(kategori);

    return Scaffold(
      appBar: AppBar(title: Text(k.nama)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: dzikirList.length,
            itemBuilder: (context, i) {
              final d = dzikirList[i];
              return DzikirCard(
                dzikir: d,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CounterScreen(dzikir: d)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
