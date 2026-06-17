import 'package:flutter/material.dart';

/// App Colors - Matches Flask web app color scheme exactly
class AppColors {
  // Primary Colors
  static const primary = Color(0xFFFF6B00);
  static const primaryDim = Color(0xFFE65A00);
  static const primaryContainer = Color(0xFFFFEDD5);
  static const primaryFixed = Color(0xFFFFB366);

  // Secondary Colors
  static const secondary = Color(0xFF4A90A4);
  static const secondaryContainer = Color(0xFFD4EBF3);

  // Tertiary Colors
  static const tertiary = Color(0xFF7CB342);
  static const tertiaryContainer = Color(0xFFE8F5E0);

  // Background Colors
  static const background = Color(0xFFFFF8F3);
  static const surface = Color(0xFFFFF8F3);
  static const surfaceContainer = Color(0xFFFFF0E6);
  static const surfaceContainerLow = Color(0xFFFFFAF5);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);

  // Text Colors
  static const onPrimary = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFF2D2A26);
  static const onSurfaceVariant = Color(0xFF6B655F);
  static const outline = Color(0xFFA8A098);
  static const outlineVariant = Color(0xFFE0D8CF);

  // Status Colors
  static const success = Color(0xFF4CAF50);
  static const error = Color(0xFFF44336);
  static const warning = Color(0xFFFF9800);
  static const info = Color(0xFF2196F3);

  // Mood Colors
  static const moodHappy = Color(0xFF4CAF50);
  static const moodSad = Color(0xFFF44336);
  static const moodActive = Color(0xFF2196F3);
  static const moodTired = Color(0xFFFF9800);

  // Activity Type Colors
  static const activityClass = Color(0xFFFF6B00);
  static const activityMeal = Color(0xFF4CAF50);
  static const activityNap = Color(0xFF4A90A4);
  static const activityPlay = Color(0xFF7CB342);

  // Schedule Colors
  static const scheduleAmber = Color(0xFFFFB300);
  static const scheduleRose = Color(0xFFE91E63);
  static const scheduleIndigo = Color(0xFF3F51B5);
  static const scheduleGreen = Color(0xFF4CAF50);
  static const scheduleSky = Color(0xFF03A9F4);

  // Transparent overlays
  static final primaryWithOpacity = primary.withOpacity(0.1);
  static final primaryWith20Opacity = primary.withOpacity(0.2);
}
