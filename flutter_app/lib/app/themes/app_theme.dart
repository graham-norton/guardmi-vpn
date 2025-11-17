import 'package:flutter/material.dart';

class AppTheme {
  // Color constants from original React Native app
  static const Color primary = Color(0xFF00b59c);
  static const Color accent = Color(0xFFf1c40f);
  static const Color background = Color(0xFFf0fff4);

  // Gradient colors
  static const List<Color> gradientLight = [Color(0xFFf0fff4), Color(0xFFc3ffe8)];
  static const List<Color> gradientConnected = [Color(0xFFccf0eb), Color(0xFF00907c), Color(0xFF00b59c)];
  static const List<Color> gradientConnecting = [Color(0xFFfff0d0), Color(0xFFcc9313), Color(0xFFffb818)];
  static const List<Color> gradientDisconnected = [Color(0xFFd8d8d8), Color(0xFF666666), Color(0xFF808080)];

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    primaryColor: primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black87),
      titleTextStyle: TextStyle(
        color: Colors.black87,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    primaryColor: primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF1a1a1a),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
  );

  // Linear gradient helper
  static LinearGradient getConnectionGradient(String status) {
    switch (status.toLowerCase()) {
      case 'connected':
        return const LinearGradient(
          colors: gradientConnected,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case 'connecting':
        return const LinearGradient(
          colors: gradientConnecting,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      default:
        return const LinearGradient(
          colors: gradientDisconnected,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }
}
