import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleAngelusReminders(bool isTamil) async {
    await _scheduleDaily(1, 6, 0, isTamil ? "காலை மூவேளை ஜெபம்" : "Morning Angelus", isTamil ? "காலை 6 மணி ஜெப நேரம்" : "Time for the 6:00 AM Angelus prayer.");
    await _scheduleDaily(2, 12, 0, isTamil ? "மதிய மூவேளை ஜெபம்" : "Noon Angelus", isTamil ? "மதியம் 12 மணி ஜெப நேரம்" : "Time for the 12:00 PM Angelus prayer.");
    await _scheduleDaily(3, 18, 0, isTamil ? "மாலை மூவேளை ஜெபம்" : "Evening Angelus", isTamil ? "மாலை 6 மணி ஜெப நேரம்" : "Time for the 6:00 PM Angelus prayer.");
  }

  Future<void> _scheduleDaily(int id, int hour, int minute, String title, String body) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'angelus_channel',
          'Angelus Reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}