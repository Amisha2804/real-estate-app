import 'package:flutter/material.dart';

/// EstateHub palette — soft, premium, calm.
/// Emerald primary for trust, warm amber accent, neutral surfaces.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF0F766E); // emerald-teal
  static const Color primaryDark = Color(0xFF0B5A54);
  static const Color primarySoft = Color(0xFFE6F4F1);
  static const Color accent = Color(0xFFF59E0B); // warm amber
  static const Color accentSoft = Color(0xFFFDF1DC);

  // Light surfaces
  static const Color lightBg = Color(0xFFF6F8F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE8ECEE);

  // Dark surfaces
  static const Color darkBg = Color(0xFF0E1416);
  static const Color darkSurface = Color(0xFF161D20);
  static const Color darkCard = Color(0xFF1B2327);
  static const Color darkBorder = Color(0xFF263035);

  // Text — light
  static const Color textPrimary = Color(0xFF14181A);
  static const Color textSecondary = Color(0xFF5C6B72);
  static const Color textTertiary = Color(0xFF94A3AB);

  // Text — dark
  static const Color darkTextPrimary = Color(0xFFF1F5F6);
  static const Color darkTextSecondary = Color(0xFFA7B4BA);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFE11D48);
  static const Color info = Color(0xFF2563EB);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F766E), Color(0xFF0EA5A0)],
  );

  static const LinearGradient imageScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC000000)],
  );
}
