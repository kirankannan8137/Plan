import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String date;

  @HiveField(3)
  final String time;

  @HiveField(4)
  final String priority;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final bool isCompleted;

  @HiveField(7)
  final DateTime createAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.date,
    required this.time,
    required this.priority,
    required this.category,
    this.isCompleted = false,
    required this.createAt,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    String? date,
    String? time,
    String? priority,
    String? category,
    bool? isCompleted,
    DateTime? createAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      createAt: createAt ?? this.createAt,
    );
  }
}
