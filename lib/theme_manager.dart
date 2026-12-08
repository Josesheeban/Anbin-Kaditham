import 'package:flutter/material.dart';

class ThemeManager {
  // Notifier to hold the current theme state
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  // Function to toggle theme
  static void toggleTheme(bool isDark) {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}