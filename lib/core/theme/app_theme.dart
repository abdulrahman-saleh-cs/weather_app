import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_text_styles.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData _dark({String? fontFamily}) => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.primaryDark,
    // `null` keeps the phone's font; a family applies to every text style.
    fontFamily: fontFamily,
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      titleLarge: AppTextStyles.titleLarge,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      labelMedium: AppTextStyles.labelMedium,
    ),
  );

  static final ThemeData darkTheme = _dark();

  static final ThemeData darkThemeArabic = _dark(fontFamily: AppFonts.arabic);

  /// The theme for a language code (`'en'` or `'ar'`).
  static ThemeData forLanguage(String languageCode) =>
      languageCode == 'ar' ? darkThemeArabic : darkTheme;
}
