import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vibration/vibration.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);
  }

  static Future<void> createChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'geofence_alarm_channel',
      'Geofence Alarms',
      description: 'Triggered when you enter a saved destination radius',
      importance: Importance.high,
      playSound: true,
    );
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  static Future<void> showAlarm(String alarmName, String alarmId) async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(pattern: [500, 1000, 500, 1000], repeat: 2);
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'geofence_alarm_channel',
      'Geofence Alarms',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      fullScreenIntent: true,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notifications.show(
      alarmId.hashCode,
      'You are near: $alarmName',
      'Tap to open the app',
      details,
    );
  }

  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
    Vibration.cancel();
  }
}
