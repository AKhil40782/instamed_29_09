import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkTheme = false;
  static const String _themeKey = 'isDarkTheme';

  ThemeProvider() {
    _loadTheme();
  }

  bool get isDarkTheme => _isDarkTheme;

  ThemeData get themeData => _isDarkTheme ? darkTheme : lightTheme;

  // Light Theme
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Off-white
    cardColor: const Color(0xFFFFFFFF), // Pure white for cards
    primaryColor: const Color(0xFF00C4B4), // Teal
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF00C4B4), // Teal for headers
      secondary: Color(0xFF80DEEA), // Light cyan for buttons
      error: Color(0xFFFF5252), // Red for errors
      surface: Color(0xFFFFFFFF), // White for text fields
    ),
    textTheme: const TextTheme(
      bodyLarge:
          TextStyle(color: Color(0xFF1A1A1A)), // Near-black for primary text
      bodyMedium: TextStyle(color: Color(0xFF00C4B4)), // Teal for labels
    ),
    dividerColor: const Color(0xFF80DEEA), // Light cyan for borders
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF80DEEA), // Light cyan for buttons
        foregroundColor: const Color(0xFF1A1A1A), // Near-black text on buttons
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFF80DEEA), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFF00C4B4), width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: TextStyle(color: Color(0xFF00C4B4)), // Teal for labels
      filled: true,
      fillColor: Color(0xFFFFFFFF), // White for text fields
    ),
  );

  // Dark Theme
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF121212), // Near-black
    cardColor: const Color(0xFF1E1E1E), // Slightly lighter for cards
    primaryColor: const Color(0xFFFF6200), // Dark orange
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFFF6200), // Dark orange for headers
      secondary: Color(0xFFFFAB40), // Lighter orange for buttons
      error: Color(0xFFFF5252), // Red for errors
      surface: Color(0xFF2D2D2D), // Slightly lighter for text fields
    ),
    textTheme: const TextTheme(
      bodyLarge:
          TextStyle(color: Color(0xFFE0E0E0)), // Light gray for primary text
      bodyMedium:
          TextStyle(color: Color(0xFFFFAB40)), // Lighter orange for labels
    ),
    dividerColor: const Color(0xFFFF6200), // Dark orange for borders
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFFFAB40), // Lighter orange for buttons
        foregroundColor: const Color(0xFFE0E0E0), // Light gray text on buttons
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFFFF6200), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Color(0xFFFFAB40), width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle:
          TextStyle(color: Color(0xFFFFAB40)), // Lighter orange for labels
      filled: true,
      fillColor: Color(0xFF2D2D2D), // Slightly lighter for text fields
    ),
  );

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkTheme = prefs.getBool(_themeKey) ?? false; // Default to light theme
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkTheme = !_isDarkTheme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkTheme);
    notifyListeners();
  }
}
