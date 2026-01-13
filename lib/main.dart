import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  final storageService = StorageService();
  await storageService.init();
  
  final notificationService = NotificationService();
  await notificationService.init();
  
  // Reschedule reminder if previously set
  final reminderTime = await storageService.getReminderTime();
  if (reminderTime != null) {
    await notificationService.scheduleDailyReminder(reminderTime);
  }
  
  runApp(StudyPulseLiteApp(storageService: storageService));
}

class StudyPulseLiteApp extends StatelessWidget {
  final StorageService storageService;
  
  const StudyPulseLiteApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyPulse Lite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomePage(storageService: storageService),
    );
  }
}
