// lib/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'color_palette.dart';
import 'text_styles.dart';
import 'dimens.dart';

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      // Colors
      colorScheme: ColorScheme.light(
        primary: ColorPalette.primary,
        secondary: ColorPalette.secondary,
        surface: ColorPalette.surface,
        background: ColorPalette.background,
        error: ColorPalette.error,
        onPrimary: ColorPalette.textOnPrimary,
        onSecondary: ColorPalette.textOnSecondary,
        onSurface: ColorPalette.textPrimary,
        onBackground: ColorPalette.textPrimary,
        onError: ColorPalette.textOnError,
        brightness: Brightness.light,
      ),
      
      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyles.h1,
        displayMedium: TextStyles.h2,
        displaySmall: TextStyles.h3,
        headlineMedium: TextStyles.h4,
        headlineSmall: TextStyles.h5,
        titleLarge: TextStyles.h6,
        titleMedium: TextStyles.bodyLarge,
        titleSmall: TextStyles.bodyMedium,
        bodyLarge: TextStyles.bodyLarge,
        bodyMedium: TextStyles.bodyMedium,
        bodySmall: TextStyles.bodySmall,
        labelLarge: TextStyles.buttonLarge,
        labelMedium: TextStyles.buttonMedium,
        labelSmall: TextStyles.buttonSmall,
      ),
      
      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: ColorPalette.primary,
        foregroundColor: Colors.white,
        elevation: Dimens.elevationMedium,
        centerTitle: true,
        titleTextStyle: TextStyles.h6.copyWith(color: Colors.white),
        toolbarTextStyle: TextStyles.bodyLarge.copyWith(color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorPalette.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimens.spaceL,
            vertical: Dimens.spaceS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.radiusM),
          ),
          elevation: Dimens.elevationLow,
          minimumSize: const Size(double.infinity, Dimens.buttonHeightMedium),
          textStyle: TextStyles.buttonMedium,
        ),
      ),
      
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColorPalette.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimens.spaceM,
            vertical: Dimens.spaceS,
          ),
          textStyle: TextStyles.buttonMedium.copyWith(color: ColorPalette.primary),
        ),
      ),
      
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColorPalette.primary,
          side: const BorderSide(color: ColorPalette.primary),
          padding: const EdgeInsets.symmetric(
            horizontal: Dimens.spaceL,
            vertical: Dimens.spaceS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimens.radiusM),
          ),
          textStyle: TextStyles.buttonMedium.copyWith(color: ColorPalette.primary),
        ),
      ),
      
      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColorPalette.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
          borderSide: const BorderSide(color: ColorPalette.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
          borderSide: const BorderSide(color: ColorPalette.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
          borderSide: const BorderSide(color: ColorPalette.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
          borderSide: const BorderSide(color: ColorPalette.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
          borderSide: const BorderSide(color: ColorPalette.error, width: 2),
        ),
        contentPadding: const EdgeInsets.all(Dimens.spaceM),
        hintStyle: TextStyles.bodyMedium.copyWith(color: ColorPalette.textSecondary),
        labelStyle: TextStyles.labelLarge.copyWith(color: ColorPalette.textPrimary),
        errorStyle: TextStyles.bodySmall.copyWith(color: ColorPalette.error),
        floatingLabelStyle: TextStyle(color: ColorPalette.primary),
      ),
      
      // Card
      cardTheme: CardTheme(
        color: ColorPalette.surface,
        elevation: Dimens.elevationLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusM),
        ),
        margin: const EdgeInsets.all(Dimens.spaceS),
      ),
      
      // Dialog
      dialogTheme: DialogTheme(
        backgroundColor: ColorPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusM),
        ),
        titleTextStyle: TextStyles.h5,
        contentTextStyle: TextStyles.bodyMedium,
      ),
      
      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: ColorPalette.chipBackground,
        selectedColor: ColorPalette.primary,
        disabledColor: ColorPalette.textDisabled,
        labelStyle: TextStyles.labelMedium,
        secondaryLabelStyle: TextStyles.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: Dimens.spaceS,
          vertical: Dimens.spaceXS,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusRound),
        ),
        side: BorderSide.none,
        checkmarkColor: Colors.white,
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: ColorPalette.divider,
        thickness: 1,
        space: Dimens.spaceM,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ColorPalette.primary,
        foregroundColor: Colors.white,
        elevation: Dimens.elevationMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusRound),
        ),
        sizeConstraints: const BoxConstraints(
          minWidth: 56,
          minHeight: 56,
        ),
      ),
      
      // Snackbar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ColorPalette.surface,
        contentTextStyle: TextStyles.bodyMedium,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.radiusS),
        ),
        elevation: Dimens.elevationMedium,
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: ColorPalette.surface,
        selectedItemColor: ColorPalette.primary,
        unselectedItemColor: ColorPalette.textSecondary,
        selectedLabelStyle: TextStyles.labelSmall,
        unselectedLabelStyle: TextStyles.labelSmall,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: Dimens.elevationMedium,
      ),
      
      // Tab Bar
      tabBarTheme: TabBarTheme(
        labelColor: ColorPalette.primary,
        unselectedLabelColor: ColorPalette.textSecondary,
        labelStyle: TextStyles.buttonMedium,
        unselectedLabelStyle: TextStyles.buttonMedium,
        indicator: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ColorPalette.primary,
              width: 2,
            ),
          ),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
      
      // Progress Indicator
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: ColorPalette.primary,
        linearTrackColor: ColorPalette.outline,
        circularTrackColor: ColorPalette.outline,
      ),
      
      // Other
      useMaterial3: true,
      brightness: Brightness.light,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      scaffoldBackgroundColor: ColorPalette.background,
      dividerColor: ColorPalette.divider,
    );
  }
  
  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final light = lightTheme();
    
    return base.copyWith(
      // Colors
      colorScheme: const ColorScheme.dark(
        primary: ColorPalette.primaryLight,
        secondary: ColorPalette.secondaryLight,
        surface: Color(0xFF1E1E1E),
        background: Color(0xFF121212),
        error: Color(0xFFCF6679),
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        onBackground: Colors.white,
        onError: Colors.white,
      ),
      
      // Text Theme
      textTheme: base.textTheme.copyWith(
        displayLarge: TextStyles.h1.copyWith(color: Colors.white),
        displayMedium: TextStyles.h2.copyWith(color: Colors.white),
        displaySmall: TextStyles.h3.copyWith(color: Colors.white),
        headlineMedium: TextStyles.h4.copyWith(color: Colors.white),
        headlineSmall: TextStyles.h5.copyWith(color: Colors.white),
        titleLarge: TextStyles.h6.copyWith(color: Colors.white),
        titleMedium: TextStyles.bodyLarge.copyWith(color: Colors.white),
        titleSmall: TextStyles.bodyMedium.copyWith(color: Colors.white70),
        bodyLarge: TextStyles.bodyLarge.copyWith(color: Colors.white),
        bodyMedium: TextStyles.bodyMedium.copyWith(color: Colors.white70),
        bodySmall: TextStyles.bodySmall.copyWith(color: Colors.white60),
        labelLarge: TextStyles.buttonLarge.copyWith(color: Colors.white),
        labelMedium: TextStyles.buttonMedium.copyWith(color: Colors.white),
        labelSmall: TextStyles.buttonSmall.copyWith(color: Colors.white),
      ),
      
      // App Bar
      appBarTheme: light.appBarTheme.copyWith(
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      
      // Input
      inputDecorationTheme: light.inputDecorationTheme.copyWith(
        fillColor: const Color(0xFF2D2D2D),
        hintStyle: TextStyles.bodyMedium.copyWith(color: Colors.white54),
        labelStyle: TextStyles.labelLarge.copyWith(color: Colors.white70),
        errorStyle: TextStyles.bodySmall.copyWith(color: const Color(0xFFCF6679)),
      ),
      
      // Card
      cardTheme: light.cardTheme.copyWith(
        color: const Color(0xFF1E1E1E),
      ),
      
      // Dialog
      dialogTheme: light.dialogTheme.copyWith(
        backgroundColor: const Color(0xFF2D2D2D),
      ),
      
      // Chip
      chipTheme: light.chipTheme.copyWith(
        backgroundColor: const Color(0xFF2D2D2D),
      ),
      
      // Bottom Navigation Bar
      bottomNavigationBarTheme: light.bottomNavigationBarTheme.copyWith(
        backgroundColor: const Color(0xFF1E1E1E),
      ),
      
      // Divider
      dividerTheme: const DividerThemeData(
        color: Color(0xFF333333),
        thickness: 1,
        space: Dimens.spaceM,
      ),
      
      // Scaffold
      scaffoldBackgroundColor: const Color(0xFF121212),
      
      // Other
      brightness: Brightness.dark,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
  
  // Méthode pour obtenir le thème selon le mode
  static ThemeData getTheme({bool isDarkMode = false}) {
    return isDarkMode ? darkTheme() : lightTheme();
  }
}