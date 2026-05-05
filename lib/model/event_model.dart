import 'package:hive/hive.dart';

part 'event_model.g.dart';

@HiveType(typeId: 1)
class EventModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String date;

  @HiveField(3)
  final String time;

  @HiveField(4)
  final String location;

  @HiveField(5)
  final bool alert30Min;

  @HiveField(6)
  final bool emailReminder;

  @HiveField(7)
  final DateTime createAt;

  @HiveField(8)
  final bool isCompleted;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    this.alert30Min = true,
    this.emailReminder = false,
    required this.createAt,
    this.isCompleted = false,
  });

  EventModel copyWith({
    int? id,
    String? title,
    String? date,
    String? time,
    String? location,
    bool? alert30Min,
    bool? emailReminder,
    DateTime? createAt,
    bool? isCompleted,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      location: location ?? this.location,
      alert30Min: alert30Min ?? this.alert30Min,
      emailReminder: emailReminder ?? this.emailReminder,
      createAt: createAt ?? this.createAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
