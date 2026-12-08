import 'package:flutter/material.dart';

class LanguageManager {
  // Holds the current state (True = Tamil, False = English)
  static final ValueNotifier<bool> isTamilNotifier = ValueNotifier(true);

  // Function to switch language
  static void toggleLanguage(bool isTamil) {
    isTamilNotifier.value = isTamil;
  }
}