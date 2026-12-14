import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand Palette
  static const Color primary = Color(0xFF0891B2); // Cyan / Teal accent
  static const Color primaryDark = Color(0xFF06748F);
  static const Color lightBg = Color(0xFFE6F6FA); // Calm light background
  static const Color lightCardBg = Colors.white;
  static const Color darkBg = Color(0xFF0B1A22);
  static const Color darkCardBg = Color(0xFF0F2530); // Dark navy card surface
  static const Color error = Color(0xFFE5484D);

  // Text Colors - Light
  static const Color textPrimaryLight = Color(0xFF0F2530);
  static const Color textSecondaryLight = Color(0xFF64748B);

  // Text Colors - Dark
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Status & Category Badges
  static const Color unreadBadgeBg = Color(0xFF0891B2);
  static const Color unreadBadgeText = Colors.white;
  
  static const Color categoryExams = Color(0xFF8B5CF6);
  static const Color categoryClasses = Color(0xFF0284C7);
  static const Color categoryGeneral = Color(0xFF059669);
}
