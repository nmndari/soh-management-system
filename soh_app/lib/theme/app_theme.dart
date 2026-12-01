import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF172B49);
  static const navyDeep = Color(0xFF142640);
  static const brandBlue = Color(0xFF304F7D);
  static const blue = Color(0xFF5276A6);
  static const background = Color(0xFFF6F8FB);
  static const ink = Color(0xFF202E43);
  static const muted = Color(0xFF8792A2);
  static const border = Color(0xFFE7ECF3);
  static const green = Color(0xFF39976B);
  static const orange = Color(0xFFE08A46);
  static const purple = Color(0xFF8263B0);
  static const red = Color(0xFFBE5058);
}

class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandBlue,
      primary: AppColors.brandBlue,
      surface: Colors.white,
      error: AppColors.red,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        hintStyle: const TextStyle(color: Color(0xFFAAB3C0), fontSize: 14),
        prefixIconColor: AppColors.muted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.red),
        ),
      ),
    );
  }
}
