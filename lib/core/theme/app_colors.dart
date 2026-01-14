import 'package:flutter/material.dart';

class AppColors {
  // Midnight Blue Palette (Dark Mode - Premium)
  static const Color primary = Color(0xFF4FC3F7); // Lighter Blue for better contrast on dark
  static const Color secondary = Color(0xFF29B6F6); // Vivid Blue
  static const Color accent = Color(0xFF00E5FF); // Cyan
  
  static const Color deepBackground = Color(0xFF050C15); // Deepest Midnight
  static const Color lightBackground = Color(0xFF102035); // Card/Surface
  
  // Text Colors
  static const Color textDark = Color(0xFFFFFFFF); 
  static const Color textLight = Color(0xFFB0BEC5);
  static const Color textGrey = Color(0xFF78909C);

  // Semantic
  static const Color success = Color(0xFF66BB6A);
  static const Color error = Color(0xFFEF5350);
  static const Color warning = Color(0xFFFFA726);

  // Glass Effects
  static const Color glassStart = Color(0x1AFFFFFF); // 10% White
  static const Color glassEnd = Color(0x0DFFFFFF);   // 5% White
  static const Color glassBorder = Color(0x33FFFFFF); // 20% White

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Role Specific
  static const Color worshiperPrimary = Color(0xFF4FC3F7);
  static const Color leaderPrimary = Color(0xFFFFA726); // Orange for Leaders to differentiate
}
