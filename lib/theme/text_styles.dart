// lib/constants/text_styles.dart
import 'package:flutter/material.dart';
import 'color_palette.dart';

class TextStyles {
  // Headings (Material Design 3 compatible)
  static const TextStyle displayLarge = TextStyle(
    fontSize: 57,
    fontWeight: FontWeight.w400,
    height: 1.12,
    letterSpacing: -0.25,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle displayMedium = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.w400,
    height: 1.16,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w400,
    height: 1.22,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    height: 1.25,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 1.29,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    height: 1.33,
    color: ColorPalette.textPrimary,
  );
  
  // Titles
  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w500,
    height: 1.27,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.33,
    letterSpacing: 0.15,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.43,
    letterSpacing: 0.1,
    color: ColorPalette.textPrimary,
  );
  
  // Body text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.5,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.43,
    letterSpacing: 0.25,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.33,
    letterSpacing: 0.4,
    color: ColorPalette.textPrimary,
  );
  
  // Label (Buttons)
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.43,
    letterSpacing: 0.1,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.33,
    letterSpacing: 0.5,
    color: ColorPalette.textPrimary,
  );
  
  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.45,
    letterSpacing: 0.5,
    color: ColorPalette.textPrimary,
  );
  
  // Legacy styles (pour compatibilité)
  static const TextStyle h1 = displayLarge;
  static const TextStyle h2 = displayMedium;
  static const TextStyle h3 = displaySmall;
  static const TextStyle h4 = headlineLarge;
  static const TextStyle h5 = headlineMedium;
  static const TextStyle h6 = headlineSmall;
  static const TextStyle subtitle1 = titleLarge;
  static const TextStyle subtitle2 = titleMedium;
  static const TextStyle body1 = bodyLarge;
  static const TextStyle body2 = bodyMedium;
  static const TextStyle button = labelLarge;
  static const TextStyle caption = bodySmall;
  static const TextStyle overline = labelSmall;
  
  // App-specific styles
  static TextStyle get defenseTitle => titleMedium.copyWith(
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle get defenseSubtitle => bodyMedium.copyWith(
    color: ColorPalette.textSecondary,
  );
  
  static TextStyle get defenseStatus => labelMedium.copyWith(
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static TextStyle get juryName => titleSmall.copyWith(
    fontWeight: FontWeight.w500,
  );
  
  static TextStyle get juryRole => bodySmall.copyWith(
    color: ColorPalette.textSecondary,
  );
  
  static TextStyle get studentName => titleMedium.copyWith(
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle get studentId => bodySmall.copyWith(
    color: ColorPalette.textSecondary,
  );
  
  static TextStyle get roomName => titleSmall.copyWith(
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle get roomCapacity => bodySmall.copyWith(
    color: ColorPalette.textSecondary,
  );
  
  static TextStyle get dateTime => bodyMedium.copyWith(
    fontWeight: FontWeight.w500,
  );
  
  static TextStyle get gradeLarge => TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: ColorPalette.primary,
  );
  
  static TextStyle get gradeMedium => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: ColorPalette.primary,
  );
  
  static TextStyle get gradeSmall => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: ColorPalette.primary,
  );
  
  static TextStyle get inputHint => bodyMedium.copyWith(
    color: ColorPalette.textSecondary,
  );
  
  static TextStyle get inputLabel => labelLarge.copyWith(
    color: ColorPalette.textPrimary,
  );
  
  static TextStyle get inputError => bodySmall.copyWith(
    color: ColorPalette.error,
  );
  
  static TextStyle get chip => labelMedium.copyWith(
    fontWeight: FontWeight.w500,
  );
  
  static TextStyle get tabLabel => labelMedium.copyWith(
    fontWeight: FontWeight.w600,
  );
  
  static TextStyle get tabUnselectedLabel => labelMedium.copyWith(
    fontWeight: FontWeight.w500,
    color: ColorPalette.textSecondary,
  );
  
  // Dark theme variants
  static TextStyle get darkDisplayLarge => displayLarge.copyWith(color: Colors.white);
  static TextStyle get darkDisplayMedium => displayMedium.copyWith(color: Colors.white);
  static TextStyle get darkDisplaySmall => displaySmall.copyWith(color: Colors.white);
  static TextStyle get darkHeadlineLarge => headlineLarge.copyWith(color: Colors.white);
  static TextStyle get darkHeadlineMedium => headlineMedium.copyWith(color: Colors.white);
  static TextStyle get darkHeadlineSmall => headlineSmall.copyWith(color: Colors.white);
  static TextStyle get darkTitleLarge => titleLarge.copyWith(color: Colors.white);
  static TextStyle get darkTitleMedium => titleMedium.copyWith(color: Colors.white);
  static TextStyle get darkTitleSmall => titleSmall.copyWith(color: Colors.white);
  static TextStyle get darkBodyLarge => bodyLarge.copyWith(color: Colors.white);
  static TextStyle get darkBodyMedium => bodyMedium.copyWith(color: Colors.white70);
  static TextStyle get darkBodySmall => bodySmall.copyWith(color: Colors.white60);
  static TextStyle get darkLabelLarge => labelLarge.copyWith(color: Colors.white);
  static TextStyle get darkLabelMedium => labelMedium.copyWith(color: Colors.white);
  static TextStyle get darkLabelSmall => labelSmall.copyWith(color: Colors.white);
  
  // Helper methods
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }
  
  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }
  
  static TextStyle withSize(TextStyle style, double size) {
    return style.copyWith(fontSize: size);
  }
  
  static TextStyle getStatusTextStyle(String status, {bool isDarkMode = false}) {
    final color = ColorPalette.getStatusColor(status);
    return labelMedium.copyWith(
      fontWeight: FontWeight.w600,
      color: isDarkMode ? color : Colors.white,
    );
  }
}