import 'dart:math';
import 'package:flutter/material.dart';

// Defines the Red, Gold, and Purple gradients
class AppThemeStyles {
  static final Map<String, LinearGradient> gradients = {
    'red': const LinearGradient(
      colors: [Color(0xFF8B0000), Color(0xFFE53935)],
      begin: Alignment.topLeft, end: Alignment.bottomRight,
    ),
    'gold': const LinearGradient(
      colors: [Color(0xFFFFD700), Color(0xFFB8860B)],
      begin: Alignment.topLeft, end: Alignment.bottomRight,
    ),
    'purple': const LinearGradient(
      colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
      begin: Alignment.topLeft, end: Alignment.bottomRight,
    ),
  };
}

// The main widget you will use in your Home Screen
class GlitterBackground extends StatelessWidget {
  final String themeKey;
  final Widget child;

  const GlitterBackground({super.key, required this.themeKey, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Background Color
        Container(
          decoration: BoxDecoration(
            gradient: AppThemeStyles.gradients[themeKey] ?? AppThemeStyles.gradients['gold'],
          ),
        ),
        // 2. Glitter Particles
        Positioned.fill(child: CustomPaint(painter: _GlitterPainter())),
        // 3. The actual app content
        child, 
      ],
    );
  }
}

// The logic that draws the dots
class _GlitterPainter extends CustomPainter {
  final Random _random = Random();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;
    // Draw 300 random dots
    for (int i = 0; i < 300; i++) {
      double x = _random.nextDouble() * size.width;
      double y = _random.nextDouble() * size.height;
      double radius = _random.nextDouble() * 1.5;
      paint.color = Colors.white.withValues(alpha: _random.nextDouble() * 0.4);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}