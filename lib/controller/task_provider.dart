import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:plan_app/core/constants/functions.dart';
import 'package:plan_app/data/task.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:plan_app/services/notification_services.dart';

class TaskProvider extends ChangeNotifier {
  List<bool> selectedPriority = [true, false, false];
  List<bool> categoriesBoolList = [false, false, false, false];
  DateTime selectedDate = DateTime.now();
  TimeOfDay? selectedTime;
  String? selectedCategory = '';

  final Task _task = Task();

  List<TaskModel> _tasksList = [];
  List<TaskModel> get tasks => _tasksList;

  Future<void> addTask(TaskModel task) async {
    await _task.addTask(task);

    _tasksList = await _task.getTasks();

    // _tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> getTasks() async {
    _tasksList = await _task.getTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(int id) async {
    // final updatedTask = _tasks[index].copyWith(
    //   isCompleted: !_tasks[index].isCompleted,
    // );
    final task = _tasksList.firstWhere((element) => element.id == id);
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await _task.updateTask("", updatedTask);
    _tasksList = await _task.getTasks();

    notifyListeners();
  }

  Future<void> deleteTask(int key) async {
    await _task.deleteTask(key);
    await getTasks();
  }

  void updatePriority(int index) {
    for (int i = 0; i < selectedPriority.length; i++) {
      selectedPriority[i] = i == index;
    }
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
    for (int i = 0; i < categoriesBoolList.length; i++) {
      categoriesBoolList[i] = false;
    }
    selectedPriority = [true, false, false];
    selectedDate = DateTime.now();
    selectedTime = null;
    selectedCategory = '';
    notifyListeners();
  }

  void updateCategoryBoolList(int index) {
    for (int i = 0; i < categoriesBoolList.length; i++) {
      categoriesBoolList[i] = false;
    }
    categoriesBoolList[index] = true;
    notifyListeners();
  }

  void updateCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void updateOutdatedTasks() async {
    await getTasks();
    final now = DateTime.now();
    _tasksList.where((task) {
      if (task.isCompleted) return false;

      // Parse date (yyyy-MM-dd)
      final date = DateTime.parse(task.date);
      
      // Default to 9:00 AM if time is "None" or invalid
      int hour = 9;
      int minute = 0;

      final timeParts = task.time.split(' ');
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

      final taskDateTime = DateTime(date.year, date.month, date.day, hour, minute);
      return taskDateTime.isBefore(now);
    }).toList().forEach((task) async {
      await toggleTaskCompletion(task.id);
      log('Automatically completed outdated task: ${task.title}');
    });
  }
}
