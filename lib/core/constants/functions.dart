import 'dart:developer';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

String formatDate(DateTime date) {
  final now = DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    return 'Today';
  }
  return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}

String formatDateToSave(DateTime date) {
  return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
}

String formatTime(TimeOfDay? time) {
  if (time == null) {
    return 'None';
  }
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return "$hour:$minute $period";
}

DateTime convertStringToDate(String dateString) {
  return DateTime.parse(dateString);
}

TimeOfDay convertStringToTime(String timeString) {
  if (timeString.isEmpty || timeString.toLowerCase() == 'none') {
    return const TimeOfDay(hour: 9, minute: 0);
  }

  try {
    final parts = timeString.split(' ');
    final timeParts = parts[0].split(':');
    int hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final period = parts.length > 1 ? parts[1].toUpperCase() : '';

    if (period == 'PM' && hour != 12) {
      hour += 12;
    } else if (period == 'AM' && hour == 12) {
      hour = 0;
    }

    return TimeOfDay(hour: hour, minute: minute);
  } catch (e) {
    return const TimeOfDay(hour: 9, minute: 0); // Safe fallback
  }
}

Future<void> pickImage({
  required BuildContext context,
  required ImageSource imageSource,
}) async {
  try {
    final image = await ImagePicker().pickImage(source: imageSource);
    if (image != null) {
      debugPrint('Image Picked ${image.path}');
    }
  } catch (e) {
    debugPrint('Error Picking Image $e');
  }
}

Color getRandomLightColor() {
  final random = Random();

  // Keep values high (200–255) → ensures light colors
  int r = 200 + random.nextInt(56);
  int g = 200 + random.nextInt(56);
  int b = 200 + random.nextInt(56);

  return Color.fromARGB(255, r, g, b);
}

String getGreeting() {
  final int hour = DateTime.now().hour;

  if (hour >= 0 && hour < 12) {
    return "Good Morning";
  } else if (hour >= 12 && hour < 17) {
    return "Good Afternoon";
  } else {
    return "Good Evening";
  }
}

String getCurrentDateAndDay() {
  final now = DateTime.now();

  final weekdays = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  final months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];

  final weekday = weekdays[now.weekday - 1];
  final month = months[now.month - 1];
  final day = now.day;
  final suffix = getDaySuffix(day);

  return "Today is $weekday, $month ${day}$suffix";
}

String getDaySuffix(int day) {
  if (day >= 11 && day <= 13) return "th";
  switch (day % 10) {
    case 1:
      return "st";
    case 2:
      return "nd";
    case 3:
      return "rd";
    default:
      return "th";
  }
}

bool isTimeBefore(TimeOfDay time) {
  final now = DateTime.now();
  final checkTime = DateTime(
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
  );
  final bool result = checkTime.isBefore(now);

  return result;
}
