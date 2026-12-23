import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Membaca SUPABASE_URL & SUPABASE_ANON_KEY dari file .env.
class SupabaseConfig {
  static String url = '';
  static String anonKey = '';
  static bool terkonfigurasi = false;

  static Future<void> muat() async {
    terkonfigurasi = false;
    try {
      if (!dotenv.isInitialized) {
        await dotenv.load(fileName: '.env');
      }
      url = (dotenv.env['SUPABASE_URL'] ?? '').trim();
      anonKey = (dotenv.env['SUPABASE_ANON_KEY'] ?? '').trim();
    } catch (_) {
      url = '';
      anonKey = '';
      return;
    }

    terkonfigurasi = url.startsWith('https://') &&
        !url.contains('GANTI') &&
        anonKey.isNotEmpty &&
        !anonKey.contains('GANTI');
  }
}
