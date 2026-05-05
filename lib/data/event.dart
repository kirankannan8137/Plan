import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart';
import 'package:plan_app/model/event_model.dart';
import 'package:plan_app/services/notification_services.dart';

class Event {
  Future<void> addEvent(EventModel event) async {
    try {
      final box = await Hive.openBox<EventModel>('events');
      await box.put(event.id, event);
      await NotificationService().showEventNotification(
        id: event.id,
        title: event.title,
        body: "Its time for your event : ${event.location}",
        date: event.date,
        time: event.time,
      );
    } catch (e) {
      debugPrint('Something went wrong ${e.toString()}');
    }
  }

  Future<List<EventModel>> getEvents() async {
    final box = await Hive.openBox<EventModel>('events');
    return box.values.toList();
  }

  Future<void> deleteEvent(String createAt, int id) async {
    try {
      final box = await Hive.openBox<EventModel>('events');
      await box.delete(id);
      await NotificationService().cancelNotification(id);
    } catch (e) {
      debugPrint('Something went wrong while deleting : ${e.toString()}');
    }
  }

  Future<void> updateEvent(EventModel event) async {
    try{
      final box = await Hive.openBox<EventModel>('events');
      await box.put(event.id, event);
      await NotificationService().updateNotification(
        id: event.id,
        title: event.title,
        body: "Its time for your event : ${event.location}",
        date: event.date,
        time: event.time,
      );
    }catch(e){
      debugPrint('Something went wrong while updating : ${e.toString()}');
    }
  }
}
