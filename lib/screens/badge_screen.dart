import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/badge.dart' as app_badge;
import '../providers/achievement_provider.dart';

/// Layar badge/achievement.
class BadgeScreen extends StatelessWidget {
  const BadgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ach = context.watch<AchievementProvider>();
    final terbuka = ach.badgesTerbuka;
    final terkunci = ach.badgesTerkunci;

    return Scaffold(
      appBar: AppBar(title: const Text('Badge & Pencapaian')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ---------- Ringkasan ----------
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00695C), Color(0xFF26A69A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emoji_events,
                        color: Colors.amber, size: 36),
                    const SizedBox(width: 12),
                    Text(
                      '${terbuka.length} / ${app_badge.daftarBadge.length} badge',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ---------- Badge terbuka ----------
              if (terbuka.isNotEmpty) ...[
                const Text(
                  'Tercapai ✓',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in terbuka)
                  _BadgeTile(badge: b, terbuka: true),
              ],

              const SizedBox(height: 16),

              // ---------- Badge terkunci ----------
              if (terkunci.isNotEmpty) ...[
                const Text(
                  'Belum Tercapai',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                for (final b in terkunci)
                  _BadgeTile(badge: b, terbuka: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final app_badge.Badge badge;
  final bool terbuka;
  const _BadgeTile({required this.badge, required this.terbuka});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: terbuka ? 2 : 0,
      color: terbuka ? null : Colors.grey.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Opacity(
              opacity: terbuka ? 1 : 0.3,
              child: Text(badge.ikon, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    badge.nama,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: terbuka
                          ? null
                          : Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    badge.deskripsi,
                    style: TextStyle(
                      fontSize: 12,
                      color: terbuka
                          ? const Color(0xFF424242)
                          : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            if (terbuka)
              const Icon(Icons.check_circle, color: Colors.green, size: 22)
            else
              const Icon(Icons.lock, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
