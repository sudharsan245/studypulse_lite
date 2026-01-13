import 'package:flutter/material.dart';

class AppTheme {
  final String name;
  final Color seedColor;
  final IconData icon;

  const AppTheme({
    required this.name,
    required this.seedColor,
    required this.icon,
  });

  static const List<AppTheme> themes = [
    AppTheme(
      name: 'Purple',
      seedColor: Color(0xFF6750A4),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Blue',
      seedColor: Color(0xFF1976D2),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Teal',
      seedColor: Color(0xFF009688),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Green',
      seedColor: Color(0xFF388E3C),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Orange',
      seedColor: Color(0xFFE65100),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Pink',
      seedColor: Color(0xFFD81B60),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Red',
      seedColor: Color(0xFFD32F2F),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Indigo',
      seedColor: Color(0xFF3F51B5),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Cyan',
      seedColor: Color(0xFF00ACC1),
      icon: Icons.circle,
    ),
    AppTheme(
      name: 'Brown',
      seedColor: Color(0xFF795548),
      icon: Icons.circle,
    ),
  ];

  static ThemeData buildLightTheme(Color seedColor) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static ThemeData buildDarkTheme(Color seedColor) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
