import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:plan_app/data/event.dart';
import 'package:plan_app/model/event_model.dart';

class EventProvider extends ChangeNotifier {
  DateTime selectedDate = DateTime.now();
  TimeOfDay? selectedTime;
  bool showImageOptions = false;

  final Event _event = Event();

  List<EventModel> _events = [];
  List<EventModel> get events => _events;

  Future<void> addEvent(EventModel event) async {
    await _event.addEvent(event);
    _events = await _event.getEvents();
    notifyListeners();
  }

  Future<void> getEvents() async {
    _events = await _event.getEvents();
    notifyListeners();
  }

  void updateDateTime(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void updateTime(TimeOfDay time) {
    selectedTime = time;
    notifyListeners();
  }

  void clearData() {
    selectedDate = DateTime.now();
    selectedTime = null;
    showImageOptions = false;
  }

  void toggleShowImageOptions() {
    showImageOptions = !showImageOptions;
    notifyListeners();
  }

  Future<void> toggleEventCompletion(String createAt) async {
    final index = _events.indexWhere((e) => e.createAt.millisecondsSinceEpoch.toString() == createAt);
    if (index != -1) {
      final updatedEvent = _events[index].copyWith(
        isCompleted: !_events[index].isCompleted,
      );
      await _event.updateEvent(updatedEvent);
      _events[index] = updatedEvent;
      notifyListeners();
    }
  }

  Future<void> deleteEvent(String createAt, int id) async {
    await _event.deleteEvent(createAt, id);
    _events = await _event.getEvents();
    notifyListeners();
  }

  Future<void> updateOutdatedEvents() async {
    await getEvents();
    final now = DateTime.now();
    _events.where((event) {
      if (event.isCompleted) return false;

      // Parse date (yyyy-MM-dd)
      final date = DateTime.parse(event.date);

      // Default to 9:00 AM if time is "None" or invalid
      int hour = 9;
      int minute = 0;

      final timeParts = event.time.split(' ');
      if (timeParts.length == 2) {
        try {
          final hhmm = timeParts[0].split(':');
          hour = int.parse(hhmm[0]);
          minute = int.parse(hhmm[1]);
          final period = timeParts[1].toUpperCase();
          if (period == 'PM' && hour != 12) hour += 12;
          if (period == 'AM' && hour == 12) hour = 0;
        } catch (_) {}
      }

      final eventDateTime =
          DateTime(date.year, date.month, date.day, hour, minute);
      return eventDateTime.isBefore(now);
    }).toList().forEach((event) async {
      await toggleEventCompletion(
          event.createAt.millisecondsSinceEpoch.toString());
      log('Automatically completed outdated event: ${event.title}');
    });
  }
}
