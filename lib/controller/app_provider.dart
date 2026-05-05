import 'package:flutter/material.dart';
import 'package:plan_app/controller/event_provider.dart';
import 'package:plan_app/controller/task_provider.dart';
import 'package:plan_app/core/constants/shared_preference.dart';
import 'package:provider/provider.dart';

class AppProvider extends ChangeNotifier {
  int tabIndex = 0; //Home Screen
  int tabIndexActivity = 0; //Activity Screen
  int onboardScreenIndex = 0;
  bool isGettingStarted = false;

  void changeTabIndex({int? index, required BuildContext context}) {
    tabIndex = index ?? 0;
    notifyListeners();
    if (tabIndex == 1) {
      context.read<EventProvider>().getEvents();
    } else {
      context.read<TaskProvider>().getTasks();
    }
  }

  void changeTabIndexActivity({required int index, required BuildContext context}) {
    tabIndexActivity = index;
    notifyListeners();
    
  }

  void changeOnboardIndex({required int index}) {
    onboardScreenIndex = index;
    notifyListeners();
  }

  void changeGettingStarted({required bool value}) {
    isGettingStarted = value;
    notifyListeners();
  }

  Future<void> saveOnboardStatus() async {
    await SharedPreference().saveOnboardStatus();
    notifyListeners();
  }
}
