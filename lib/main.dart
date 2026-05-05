import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:plan_app/controller/app_provider.dart';
import 'package:plan_app/controller/event_provider.dart';
import 'package:plan_app/controller/task_provider.dart';
import 'package:plan_app/model/event_model.dart';
import 'package:plan_app/model/task_model.dart';
import 'package:plan_app/services/notification_services.dart';
import 'package:plan_app/view/home_screen/home_screen.dart';
import 'package:plan_app/view/welcome_screen/onboarding_screen.dart';
import 'package:plan_app/view/welcome_screen/splash_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Adapters
  if (!Hive.isAdapterRegistered(TaskModelAdapter().typeId)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  if (!Hive.isAdapterRegistered(EventModelAdapter().typeId)) {
    Hive.registerAdapter(EventModelAdapter());
  }

 await NotificationService().init();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()..updateOutdatedTasks()),
        ChangeNotifierProvider(create: (_) => EventProvider()..updateOutdatedEvents()),
      ],
      child: MaterialApp(
        

        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      ),
    );
  }
}
