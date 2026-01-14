import 'package:flutter/material.dart';

class AppGradients {
  // Midnight Blue Gradients
  static const LinearGradient leaderBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A1929), // Deep Midnight Blue
      Color(0xFF1565C0), // Medium Blue
    ],
  );

  static const LinearGradient worshiperBackground = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF102027), // Dark Blue Grey
      Color(0xFF0D47A1), // Deep Blue
    ],
  );

  // Legacy/Shared
  static const LinearGradient mainBackground = worshiperBackground;
}
