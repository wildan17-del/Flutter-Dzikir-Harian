import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/achievement_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dzikir_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/statistik_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.siap) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return auth.sudahLogin ? const HomeScreen() : const LoginScreen();
  }
}
