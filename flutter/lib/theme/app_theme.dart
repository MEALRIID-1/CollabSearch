import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bgDark      = Color(0xFF0A0F1E);
  static const bgCard      = Color(0xFF111827);
  static const bgCardLight = Color(0xFF1F2937);
  static const sidebarBg   = Color(0xFF0D1424);
  static const border      = Color(0xFF1F2937);
  static const primary     = Color(0xFF6366F1);
  static const primaryDark = Color(0xFF4F46E5);
  static const secondary   = Color(0xFF10B981);
  static const warning     = Color(0xFFF59E0B);
  static const danger      = Color(0xFFEF4444);
  static const info        = Color(0xFF3B82F6);
  static const textPrimary    = Color(0xFFF9FAFB);
  static const textSecondary  = Color(0xFF9CA3AF);
  static const textMuted      = Color(0xFF4B5563);
}

ThemeData appTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgDark,
    colorScheme: const ColorScheme.dark(primary: AppColors.primary, secondary: AppColors.secondary, surface: AppColors.bgCard),
    textTheme: GoogleFonts.dmSansTextTheme(ThemeData.dark().textTheme),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
    ),
    dividerColor: AppColors.border,
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.primary : AppColors.textMuted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.primary.withOpacity(0.3) : AppColors.bgCardLight),
    ),
  );
}

Color hexToColor(String hex) {
  try { return Color(int.parse(hex.replaceFirst('#', '0xFF'))); } catch (_) { return AppColors.primary; }
}
