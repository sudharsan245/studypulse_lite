import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'config/app_theme.dart';
import 'pages/splash_screen.dart';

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

  // Get saved theme color
  final themeColorIndex = await storageService.getThemeColorIndex();
  
  runApp(StudyPulseLiteApp(
    storageService: storageService,
    initialThemeIndex: themeColorIndex,
  ));
}

class StudyPulseLiteApp extends StatefulWidget {
  final StorageService storageService;
  final int initialThemeIndex;
  
  const StudyPulseLiteApp({
    super.key,
    required this.storageService,
    required this.initialThemeIndex,
  });

  @override
  State<StudyPulseLiteApp> createState() => StudyPulseLiteAppState();

  // Static method to access the state from anywhere
  static StudyPulseLiteAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<StudyPulseLiteAppState>();
  }
}

class StudyPulseLiteAppState extends State<StudyPulseLiteApp> {
  late int _themeColorIndex;

  @override
  void initState() {
    super.initState();
    _themeColorIndex = widget.initialThemeIndex;
  }

  void updateTheme(int colorIndex) async {
    setState(() {
      _themeColorIndex = colorIndex;
    });
    await widget.storageService.setThemeColorIndex(colorIndex);
  }

  int get currentThemeIndex => _themeColorIndex;

  @override
  Widget build(BuildContext context) {
    final seedColor = AppTheme.themes[_themeColorIndex].seedColor;

    return MaterialApp(
      title: 'StudyPulse Lite',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(seedColor),
      darkTheme: AppTheme.buildDarkTheme(seedColor),
      themeMode: ThemeMode.system,
      home: SplashScreen(storageService: widget.storageService),
    );
  }
}
