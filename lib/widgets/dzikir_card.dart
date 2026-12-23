import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/dzikir.dart';
import '../providers/dzikir_provider.dart';
import 'islamic_ornament.dart';

/// Kartu dzikir: bacaan latin, arti, progres, tombol favorit.
/// Progress bar animasi + centang emas saat selesai.
class DzikirCard extends StatelessWidget {
  final Dzikir dzikir;
  final VoidCallback? onTap;

  const DzikirCard({super.key, required this.dzikir, this.onTap});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DzikirProvider>();
    final jumlah = provider.progresDzikir(dzikir.id);
    final target = provider.targetDzikir(dzikir);
    final selesai = jumlah >= target;
    final persen = target == 0 ? 0.0 : (jumlah / target).clamp(0.0, 1.0);
    final kategori = kategoriById(dzikir.kategori);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: IslamicOrnament(
          warna: selesai ? const Color(0xFFD4AF37) : kategori.warna,
          opasitas: selesai ? 0.10 : 0.06,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Badge warna kategori kecil
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: kategori.warna,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dzikir.bacaan,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dzikir.arti,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF424242),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Centang emas saat selesai
                    if (selesai)
                      Container(
                        padding: const EdgeInsets.all(4),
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
                          size: 18,
                        ),
                      )
                    else
                      IconButton(
                        icon: Icon(
                          provider.isFavorit(dzikir.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: provider.isFavorit(dzikir.id)
                              ? Colors.redAccent
                              : Colors.grey,
                          size: 22,
                        ),
                        onPressed: () =>
                            provider.toggleFavorit(dzikir.id),
                        tooltip: 'Favorit',
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0, end: persen),
                          builder: (_, value, _) =>
                              LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            backgroundColor: kategori.warnaMuda,
                            valueColor: AlwaysStoppedAnimation(
                              selesai
                                  ? const Color(0xFFD4AF37)
                                  : kategori.warna,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      selesai ? '✓' : '$jumlah/$target',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: selesai
                            ? const Color(0xFFD4AF37)
                            : kategori.warna,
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
