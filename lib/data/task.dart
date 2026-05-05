import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:plan_app/services/notification_services.dart';

class Task {
  Future<void> addTask(TaskModel task) async {
    try {
      final box = await Hive.openBox<TaskModel>('tasks');
      await box.put(task.id, task);
      await NotificationService().showTaskNotification(
        id: task.id,
        title: task.title,
        body: 'Task reminder: ${task.title}',
        date: task.date,
        time: task.time,
      );
    } catch (e) {
      debugPrint('Something went wrong ${e.toString()}');
    }
  }

  Future<List<TaskModel>> getTasks() async {
    final box = await Hive.openBox<TaskModel>('tasks');
    return box.values.toList();
  }

  Future<void> updateTask(String key, TaskModel task) async {
    try {
      final box = await Hive.openBox<TaskModel>('tasks');
      await box.put(task.id, task);
      if (task.isCompleted) {
        await NotificationService().cancelNotification(task.id);
        return;
      }
      await NotificationService().updateNotification(
        id: task.id,
        title: task.title,
        body: 'Task reminder: ${task.title}',
        date: task.date,
        time: task.time,
      );
    } catch (e) {
      debugPrint('Something went wrong while updating the task${e.toString()}');
    }
  }

  Future<void> deleteTask(int key) async {
    try {
      final box = await Hive.openBox<TaskModel>('tasks');
      await box.delete(key);
      await NotificationService().cancelNotification(key);
    } catch (e) {
      debugPrint(
        'Something went wrong while deleting the task ${e.toString()}',
      );
    }
  }

  Future<void> deleteAllTasks() async {
    final box = await Hive.openBox<TaskModel>('tasks');
    await box.clear();
  }
}
