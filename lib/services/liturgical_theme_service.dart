import 'package:flutter/material.dart';
import 'database_helper.dart';

class LiturgicalThemeService {
  LiturgicalThemeService._privateConstructor();
  static final LiturgicalThemeService instance = LiturgicalThemeService._privateConstructor();

  final ValueNotifier<Color> activeColorNotifier =
      ValueNotifier<Color>(const Color(0xFF2E7D32)); // Default Green
  final ValueNotifier<String> activeColorNameNotifier =
      ValueNotifier<String>('green');

  Color get activeColor => activeColorNotifier.value;
  String get activeColorName => activeColorNameNotifier.value;
  Color get onActiveColor => getContrastTextColor(activeColor);

  Color parseLiturgicalColor(String? colorName) {
    if (colorName == null) return const Color(0xFF2E7D32);
    switch (colorName.toLowerCase().trim()) {
      case 'red':
        return Colors.red[900]!;
      case 'gold':
      case 'white':
        return const Color(0xFFD4AF37);
      case 'purple':
      case 'violet':
        return Colors.purple[700]!;
      case 'rose':
        return Colors.pinkAccent;
      case 'green':
      default:
        return const Color(0xFF2E7D32);
    }
  }

  /// Returns black text for light liturgical colors (Gold/White) and white for darker ones
  Color getContrastTextColor(Color color) {
    return color.computeLuminance() > 0.35 ? Colors.black : Colors.white;
  }

  /// Immediately updates the global liturgical color without an extra DB query
  void setLiturgicalColor(String? colorName) {
    final String normalized = (colorName == null || colorName.trim().isEmpty)
        ? 'green'
        : colorName.toLowerCase().trim();
    activeColorNameNotifier.value = normalized;
    activeColorNotifier.value = parseLiturgicalColor(normalized);
  }

  /// Call this when the app starts or when the date changes
  Future<void> updateLiturgicalColor([DateTime? targetDate]) async {
    final DateTime date = targetDate ?? DateTime.now();

    try {
      final localData = await DatabaseHelper.instance.getContentForDate(date);
      if (localData != null && localData['color'] != null) {
        setLiturgicalColor(localData['color'].toString());
        return;
      }
    } catch (_) {}

    // Fallback Default
    setLiturgicalColor('green');
  }
}