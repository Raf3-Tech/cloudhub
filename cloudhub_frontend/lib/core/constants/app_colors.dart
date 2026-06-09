import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // MTL-inspired brand palette
  static const Color primary = Color(0xFF0A6DB7);
  static const Color primaryDark = Color(0xFF302E77);
  static const Color primaryLight = Color(0xFF253CAC);
  static const Color accent = Color(0xFFFFF200);
  static const Color accentOrange = Color(0xFFFF6900);

  // Semantic colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0A6DB7);

  // Neutral palette
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF0F4F8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderLight = Color(0xFFF1F5F9);

  // Text
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF4A5568);
  static const Color textMuted = Color(0xFF718096);
  static const Color textInverse = Color(0xFFFFFFFF);

  // Sidebar
  static const Color sidebarBg = Color(0xFF0F1629);
  static const Color sidebarActive = Color(0xFF0A6DB7);
  static const Color sidebarHover = Color(0xFF1A2744);
  static const Color sidebarText = Color(0xFFCBD5E0);
  static const Color sidebarTextActive = Color(0xFFFFFFFF);

  // Status colors
  static const Color statusActive = Color(0xFF16A34A);
  static const Color statusInactive = Color(0xFF6B7280);
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusError = Color(0xFFDC2626);

  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF0A6DB7),
    Color(0xFF302E77),
    Color(0xFF16A34A),
    Color(0xFFF59E0B),
    Color(0xFFDC2626),
    Color(0xFF8B5CF6),
  ];
}
