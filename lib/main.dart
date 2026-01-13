import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'config/app_theme.dart';
import 'pages/v3/exam_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database service (Hive)
  final databaseService = DatabaseService();
  await databaseService.init();
  
  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.init();
  
  // Get settings
  final settings = databaseService.getSettings();
  
  // Reschedule reminder if previously set
  if (settings.hasReminder) {
    await notificationService.scheduleDailyReminder(
      TimeOfDay(hour: settings.reminderHour!, minute: settings.reminderMinute!),
    );
  }
  
  runApp(StudyPulseLiteApp(
    databaseService: databaseService,
    initialThemeIndex: settings.themeColorIndex,
  ));
}

class StudyPulseLiteApp extends StatefulWidget {
  final DatabaseService databaseService;
  final int initialThemeIndex;
  
  const StudyPulseLiteApp({
    super.key,
    required this.databaseService,
    required this.initialThemeIndex,
  });

  @override
  State<StudyPulseLiteApp> createState() => StudyPulseLiteAppState();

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
    final settings = widget.databaseService.getSettings();
    settings.themeColorIndex = colorIndex;
    await widget.databaseService.saveSettings(settings);
  }

  int get currentThemeIndex => _themeColorIndex;

  @override
  Widget build(BuildContext context) {
    final seedColor = AppTheme.themes[_themeColorIndex].seedColor;

    return MaterialApp(
      title: 'StudyPulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(seedColor),
      darkTheme: AppTheme.buildDarkTheme(seedColor),
      themeMode: ThemeMode.system,
      home: SplashScreen(databaseService: widget.databaseService),
    );
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  final DatabaseService databaseService;

  const SplashScreen({super.key, required this.databaseService});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              ExamListPage(databaseService: widget.databaseService),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primaryContainer,
            ],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(
                          Icons.psychology,
                          size: 80,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'StudyPulse',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Phase 3',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Multi-Exam • Analytics • Pomodoro',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.onPrimary.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
