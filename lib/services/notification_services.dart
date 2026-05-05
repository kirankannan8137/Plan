import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:plan_app/core/constants/functions.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final flutterLocalNotifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const initialzationSettings = InitializationSettings(
      android: androidSettings,
    );

    await flutterLocalNotifications.initialize(settings: initialzationSettings);
  }

  Future<void> showTaskNotification({
    required int id,
    required String title,
    required String body,
    required String date,
    required String time,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'task_channel_id',
      'Task Notifications',
      channelDescription: 'Notifications for Task reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    // await flutterLocalNotifications.show(
    //   id: task.createAt.day,
    //   title: task.title,
    //   body: 'Task: ${task.title}',
    //   notificationDetails: notificationDetails,
    // );

    // Parse the task's date and time
    final scheduledDateTime = _parseDateTime(date, time);

    // Only schedule if the date is in the future
    if (scheduledDateTime.isBefore(DateTime.now())) {
      return;
    }

    await flutterLocalNotifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledDateTime, tz.local),
      notificationDetails: notificationDetails,
      // uiLocalNotificationDateInterpretation:
      //     UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> showEventNotification({
    required int id,
    required String title,
    required String body,
    required String date,
    required String time,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'event_channel_id',
      'Event Notifications',
      channelDescription: 'Notifications for Event reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    final scheduledDateTime = _parseDateTime(date, time);

    // Only schedule if the date is in the future
    if (scheduledDateTime.isBefore(DateTime.now())) {
      return;
    }
    try {
      await flutterLocalNotifications.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(
          scheduledDateTime.subtract(Duration(hours: 3)),
          tz.local,
        ),
        notificationDetails: notificationDetails,
        // uiLocalNotificationDateInterpretation:
        //     UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Error scheduling notification: ${e.toString()}');
    }
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotifications.cancel(id: id);
  }

  Future<void> updateNotification({
    required int id,
    required String title,
    required String body,
    required String date,
    required String time,
  }) async {
    try {
      // if (isTimeBefore(convertStringToTime(time))) {
      //   await cancelNotification(id);
      //   return;
      // }
      await cancelNotification(id);
      await showTaskNotification(
        id: id,
        title: title,
        body: body,
        date: date,
        time: time,
      );
    } catch (e) {
      debugPrint('Error updating notification: ${e.toString()}');
    }
  }

  DateTime _parseDateTime(String dateStr, String timeStr) {
    final date = DateTime.parse(dateStr);
    try {
      if (timeStr == 'None' || timeStr.isEmpty) {
        return DateTime(
          date.year,
          date.month,
          date.day,
          9,
          0,
        ); // Default to 9 AM
      }

      final parts = timeStr.split(' ');
      if (parts.length < 2) {
        return DateTime(date.year, date.month, date.day, 9, 0);
      }

      final timeParts = parts[0].split(':');
      if (timeParts.length < 2) {
        return DateTime(date.year, date.month, date.day, 9, 0);
      }

      int hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      final period = parts[1].toUpperCase();

      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      debugPrint('Error parsing date/time: $e');
      return DateTime(
        date.year,
        date.month,
        date.day,
        7,
        0,
        0,
      ); // Safe fallback
    }
  }
}
