import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const primary = Color(0xFF0B5D3B);      // deep green
  static const primaryDark = Color(0xFF073D27);
  static const accent = Color(0xFFC6F432);       // lime CTA
  static const background = Color(0xFFF7F8F4);   // off-white
  static const surface = Colors.white;
  static const textPrimary = Color(0xFF14201A);
  static const textSecondary = Color(0xFF5E6B64);
  static const border = Color(0xFFE2E6E0);

  // Slot status
  static const slotAvailable = Color(0xFF2E9E5B);
  static const slotBooked = Color(0xFF9AA5A0);
  static const slotMine = Color(0xFF2F7DE1);
  static const error = Color(0xFFD64545);

  // Sport accents
  static const futsal = Color(0xFFF28C28);
  static const padel = Color(0xFF1FA8B8);
  static const pickleball = Color(0xFF8E5BD6);
  static const cricket = Color(0xFFC9473F);
  static const badminton = Color(0xFFE91E63);   // pink
}


/// Colours that change with the theme. Light values are the originals.
extension ThemedColors on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;
  Color get textPrimary =>
      _dark ? const Color(0xFFE6ECE8) : AppColors.textPrimary;
  Color get textSecondary =>
      _dark ? const Color(0xFFA3B0A9) : AppColors.textSecondary;
  Color get surfaceColor =>
      _dark ? const Color(0xFF18211C) : AppColors.surface;
  Color get borderColor => _dark ? const Color(0xFF2E3A33) : AppColors.border;
}