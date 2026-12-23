import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'providers/achievement_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dzikir_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/statistik_provider.dart';
import 'screens/home_screen.dart';
import 'screens/konfigurasi_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.muat();
  if (SupabaseConfig.terkonfigurasi) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
  }

  await NotificationService.init();
  runApp(const DzikirApp());
}

class DzikirApp extends StatelessWidget {
  const DzikirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..muat()),
        ChangeNotifierProvider(create: (_) => DzikirProvider()..muat()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..muat()),
        ChangeNotifierProvider(create: (_) => AchievementProvider()..muat()),
        ChangeNotifierProvider(create: (_) => StatistikProvider()..muat()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) => MaterialApp(
          title: 'Dzikir Harian',
          debugShowCheckedModeBanner: false,
          themeMode: settings.modeGelap ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorSchemeSeed: const Color(0xFF00695C),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(centerTitle: true),
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: const Color(0xFF00695C),
            useMaterial3: true,
            brightness: Brightness.dark,
            appBarTheme: const AppBarTheme(centerTitle: true),
          ),
          home: const _Gate(),
        ),
      ),
    );
  }
}

class _Gate extends StatefulWidget {
  const _Gate();

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  String? _dimuatUntuk;
  String? _memuatUntuk;

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.terkonfigurasi) {
      return const KonfigurasiScreen();
    }

    final auth = context.watch<AuthProvider>();

    if (!auth.siap) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.sudahLogin) {
      _dimuatUntuk = null;
      _memuatUntuk = null;
      return const LoginScreen();
    }

    // Setelah login / sesi dipulihkan: muat ulang semua provider dari data lokal
    // yang sudah disinkronkan dari cloud.
    final uid = auth.userId;
    if (_dimuatUntuk != uid) {
      if (_memuatUntuk != uid) {
        _memuatUntuk = uid;
        final dzikirProvider = context.read<DzikirProvider>();
        final statistikProvider = context.read<StatistikProvider>();
        final achievementProvider = context.read<AchievementProvider>();
        final settingsProvider = context.read<SettingsProvider>();
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await dzikirProvider.muat();
          await statistikProvider.muat();
          await achievementProvider.muat();
          await settingsProvider.muat();
          if (!mounted) return;
          setState(() {
            _dimuatUntuk = uid;
            _memuatUntuk = null;
          });
        });
      }
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const HomeScreen();
  }
}
