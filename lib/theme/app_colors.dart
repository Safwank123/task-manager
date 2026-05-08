import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color kAppPrimary = primary;
  static const Color kAppInfo = Color(0xFF3B82F6);
  static const Color kAppSuccess = Color(0xFF10B981);
  static const Color kAppError = Color(0xFFEF4444);
  static const Color kAppWarning = Color(0xFFF59E0B);
  static const Color secondary = Color(0xFFEC4899); // Pink
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);

  // Dark Mode Colors
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color whiteB70 = Color(0xB3FFFFFF);

  static LinearGradient primaryGradient = const LinearGradient(
    colors: [primary, Color(0xFF818CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
