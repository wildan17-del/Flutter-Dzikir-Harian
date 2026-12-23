import 'package:flutter/material.dart';

/// Layar bantuan saat .env belum diisi URL & anon key Supabase.
class KonfigurasiScreen extends StatelessWidget {
  const KonfigurasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.cloud_off,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Supabase belum dikonfigurasi',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Isi file .env di folder project dengan Project URL dan anon key '
                  'dari dashboard Supabase (Project Settings > API).',
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'SUPABASE_URL=https://xxxx.supabase.co\n'
                    'SUPABASE_ANON_KEY=eyJhbGciOi...',
                    style: TextStyle(fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jangan lupa jalankan SQL di folder supabase/schema.sql '
                  'lewat SQL Editor Supabase. Setelah itu restart aplikasi.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
