import 'package:flutter/material.dart';

class AppColors {
  // Pastel Theme 🌸
  static const Color primary = Color(0xFFFFB6C1); // Baby Pink
  static const Color secondary = Color(0xFFE6E6FA); // Lavender
  static const Color accent = Color(0xFFFFDAB9); // Peach
  static const Color background = Color(0xFFFFFAF0); // Floral White
  static const Color surface = Colors.white;

  // Text
  static const Color textDark = Color(0xFF4A4A4A);
  static const Color textLight = Color(0xFF9E9E9E);

  // Status
  static const Color success = Color(0xFF98D8C8);
  static const Color warning = Color(0xFFFFA07A);
  static const Color error = Color(0xFFFF6B6B);

  // Glow Gradient
  static const LinearGradient glowGradient = LinearGradient(
    colors: [Color(0xFFFFB6C1), Color(0xFFE6E6FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
