import 'dart:io';
import 'package:flutter/foundation.dart';
// استيراد مشروط بحسب المنصة لمنع تعارض ميكانزم البناء على الويندوز
import 'package:flutter_local_notifications/flutter_local_notifications.dart' show FlutterLocalNotificationsPlugin, AndroidInitializationSettings, InitializationSettings, NotificationDetails, AndroidNotificationDetails, Importance, Priority, AndroidScheduleMode, UILocalNotificationDateInterpretation;
import 'package:local_notifier/local_notifier.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  // تعريف مرن للمتغير لتفادي تعارض محرك السي بلس بلس للويندوز
  static dynamic _androidNotifications;

  static Future<void> init() async {
    tz.initializeTimeZones();
    
    if (!kIsWeb && Platform.isAndroid) {
      _androidNotifications = FlutterLocalNotificationsPlugin();
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);
      await _androidNotifications.initialize(initializationSettings);
    } else if (!kIsWeb && Platform.isWindows) {
      await localNotifier.setup(
        appName: 'pigeon_farm_app',
        shortcutPolicy: ShortcutPolicy.requireCreate,
      );
    }
  }

  // دالة جدولة التنبيهات بناءً على نوع المنصة المستهدفة
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;

    if (!kIsWeb && Platform.isAndroid) {
      if (_androidNotifications != null) {
        await _androidNotifications.zonedSchedule(
          id,
          title,
          body,
          tz.TZDateTime.from(scheduledDate, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'pigeon_farm_channel',
              'إشعارات المزرعة',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    } else if (!kIsWeb && Platform.isWindows) {
      final duration = scheduledDate.difference(DateTime.now());
      Future.delayed(duration, () {
        LocalNotification notification = LocalNotification(
          identifier: id.toString(),
          title: title,
          body: body,
        );
        notification.show();
      });
    }
  }
}