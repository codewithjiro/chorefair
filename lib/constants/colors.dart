import 'package:flutter/cupertino.dart';

class AppColors {
  static const Color primary = Color(0xFF007AFF);
  static const Color secondary = Color(0xFF5856D6);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color danger = Color(0xFFFF3B30);

  static const Color background = Color(0xFFF2F2F7);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFE5E5EA);

  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF3C3C43);
  static const Color textTertiary = Color(0xFF8E8E93);

  static const Color divider = Color(0xFFC6C6C8);

  // Gradient for fairness score
  static const LinearGradient fairnessGradient = LinearGradient(
    colors: [Color(0xFF34C759), Color(0xFFFF9500), Color(0xFFFF3B30)],
    stops: [0.0, 0.5, 1.0],
  );
}