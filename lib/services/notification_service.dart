import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Service notifikasi pengingat dzikir pagi & petang.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
  }

  /// Minta izin notifikasi (Android 13+).
  static Future<void> mintaIzin() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static const _pagiDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'dzikir_pagi',
      'Dzikir Pagi',
      channelDescription: 'Pengingat dzikir pagi',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _petangDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'dzikir_petang',
      'Dzikir Petang',
      channelDescription: 'Pengingat dzikir petang',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _sholatDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'dzikir_sholat',
      'Dzikir Sesudah Sholat',
      channelDescription: 'Pengingat dzikir sesudah sholat',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Jadwalkan pengingat harian pagi, petang & sesudah sholat.
  static Future<void> jadwalkanPengingat({
    bool pagiAktif = true,
    int jamPagi = 6,
    int menitPagi = 0,
    bool petangAktif = true,
    int jamPetang = 17,
    int menitPetang = 0,
    bool sholatAktif = true,
    int jamSholat = 13,
    int menitSholat = 0,
  }) async {
    await _plugin.cancelAll();

    if (pagiAktif) {
      await _plugin.zonedSchedule(
        0,
        '🕌 Dzikir Pagi',
        'Waktunya berdzikir pagi hari. Bismillah!',
        _jadwalHarian(jamPagi, menitPagi),
        _pagiDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    if (petangAktif) {
      await _plugin.zonedSchedule(
        1,
        '🌙 Dzikir Petang',
        'Waktunya berdzikir petang hari. Bismillah!',
        _jadwalHarian(jamPetang, menitPetang),
        _petangDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }

    if (sholatAktif) {
      await _plugin.zonedSchedule(
        2,
        '📿 Dzikir Sesudah Sholat',
        'Jangan lupa dzikir sesudah sholat!',
        _jadwalHarian(jamSholat, menitSholat),
        _sholatDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Batalkan semua pengingat.
  static Future<void> batalkanSemua() async {
    await _plugin.cancelAll();
  }

  static tz.TZDateTime _jadwalHarian(int jam, int menit) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, jam, menit);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
