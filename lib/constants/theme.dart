// lib/constants/theme.dart
import 'package:flutter/material.dart';
import 'color_palette.dart';
import 'text_styles.dart';
import 'dimens.dart';

/// Constantes et configurations du thème de l'application
class AppThemeData {
  // Couleurs du thème (alias pour compatibilité)
  static const Color primaryColor = ColorPalette.primary;
  static const Color secondaryColor = ColorPalette.secondary;
  static const Color accentColor = ColorPalette.accent;
  static const Color errorColor = ColorPalette.error;
  static const Color warningColor = ColorPalette.warning;
  static const Color successColor = ColorPalette.success;
  static const Color infoColor = ColorPalette.info;
  static const Color backgroundColor = ColorPalette.background;
  static const Color surfaceColor = ColorPalette.surface;
  static const Color textColor = ColorPalette.textPrimary;
  static const Color textLightColor = ColorPalette.textSecondary;
  
  // Configuration du thème clair
  static ThemeData lightTheme = ThemeData(
    // Schéma de couleurs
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
    ),
    
    // Thème de texte
    textTheme: TextTheme(
      displayLarge: TextStyles.displayLarge,
      displayMedium: TextStyles.displayMedium,
      displaySmall: TextStyles.displaySmall,
      headlineLarge: TextStyles.headlineLarge,
      headlineMedium: TextStyles.headlineMedium,
      headlineSmall: TextStyles.headlineSmall,
      titleLarge: TextStyles.titleLarge,
      titleMedium: TextStyles.titleMedium,
      titleSmall: TextStyles.titleSmall,
      bodyLarge: TextStyles.bodyLarge,
      bodyMedium: TextStyles.bodyMedium,
      bodySmall: TextStyles.bodySmall,
      labelLarge: TextStyles.labelLarge,
      labelMedium: TextStyles.labelMedium,
      labelSmall: TextStyles.labelSmall,
    ),
    
    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: ColorPalette.primary,
      foregroundColor: Colors.white,
      elevation: Dimens.appBarElevation,
      centerTitle: true,
      titleTextStyle: TextStyles.h6.copyWith(color: Colors.white),
      toolbarTextStyle: TextStyles.bodyLarge.copyWith(color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    
    // Boutons
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorPalette.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: Dimens.spaceL,
          vertical: Dimens.spaceS,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimens.buttonRadius),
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
          borderRadius: BorderRadius.circular(Dimens.buttonRadius),
        ),
        textStyle: TextStyles.buttonMedium.copyWith(color: ColorPalette.primary),
      ),
    ),
    
    // Champs de saisie
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ColorPalette.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.error, width: 2),
      ),
      contentPadding: const EdgeInsets.all(Dimens.inputPadding),
      hintStyle: TextStyles.bodyMedium.copyWith(color: ColorPalette.textSecondary),
      labelStyle: TextStyles.labelLarge.copyWith(color: ColorPalette.textPrimary),
      errorStyle: TextStyles.bodySmall.copyWith(color: ColorPalette.error),
      floatingLabelStyle: TextStyle(color: ColorPalette.primary),
    ),
    
    // Cartes
    cardTheme: CardTheme(
      color: ColorPalette.surface,
      elevation: Dimens.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.cardRadius),
      ),
      margin: const EdgeInsets.all(Dimens.cardMargin),
    ),
    
    // Dialogues
    dialogTheme: DialogTheme(
      backgroundColor: ColorPalette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.dialogRadius),
      ),
      titleTextStyle: TextStyles.h5,
      contentTextStyle: TextStyles.bodyMedium,
    ),
    
    // Puces (Chips)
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
        borderRadius: BorderRadius.circular(Dimens.chipRadius),
      ),
      side: BorderSide.none,
      checkmarkColor: Colors.white,
    ),
    
    // Séparateurs
    dividerTheme: const DividerThemeData(
      color: ColorPalette.divider,
      thickness: Dimens.dividerThickness,
      space: Dimens.dividerSpace,
    ),
    
    // Bouton d'action flottant
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: ColorPalette.primary,
      foregroundColor: Colors.white,
      elevation: Dimens.fabElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.fabRadius),
      ),
      sizeConstraints: const BoxConstraints(
        minWidth: Dimens.fabSize,
        minHeight: Dimens.fabSize,
      ),
    ),
    
    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ColorPalette.surface,
      contentTextStyle: TextStyles.bodyMedium,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.snackbarRadius),
      ),
      elevation: Dimens.elevationMedium,
    ),
    
    // Barre de navigation inférieure
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: ColorPalette.surface,
      selectedItemColor: ColorPalette.primary,
      unselectedItemColor: ColorPalette.textSecondary,
      selectedLabelStyle: TextStyles.labelSmall,
      unselectedLabelStyle: TextStyles.labelSmall,
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: Dimens.bottomNavElevation,
    ),
    
    // Barre d'onglets
    tabBarTheme: TabBarTheme(
      labelColor: ColorPalette.primary,
      unselectedLabelColor: ColorPalette.textSecondary,
      labelStyle: TextStyles.buttonMedium,
      unselectedLabelStyle: TextStyles.buttonMedium,
      indicator: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorPalette.primary,
            width: Dimens.tabBarIndicatorHeight,
          ),
        ),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
    ),
    
    // Indicateurs de progression
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: ColorPalette.primary,
      linearTrackColor: ColorPalette.outline,
      circularTrackColor: ColorPalette.outline,
    ),
    
    // Autres configurations
    useMaterial3: true,
    brightness: Brightness.light,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: ColorPalette.background,
    dividerColor: ColorPalette.divider,
    highlightColor: ColorPalette.primary.withOpacity(0.1),
    splashColor: ColorPalette.primary.withOpacity(0.2),
  );
  
  // Configuration du thème sombre
  static ThemeData darkTheme = ThemeData(
    // Schéma de couleurs
    colorScheme: const ColorScheme.dark(
      primary: ColorPalette.primary,
      secondary: ColorPalette.secondary,
      surface: Color(0xFF1E1E1E),
      background: Color(0xFF121212),
      error: ColorPalette.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: Colors.white,
      onBackground: Colors.white,
      onError: Colors.white,
    ),
    
    // Thème de texte
    textTheme: TextTheme(
      displayLarge: TextStyles.darkDisplayLarge,
      displayMedium: TextStyles.darkDisplayMedium,
      displaySmall: TextStyles.darkDisplaySmall,
      headlineLarge: TextStyles.darkHeadlineLarge,
      headlineMedium: TextStyles.darkHeadlineMedium,
      headlineSmall: TextStyles.darkHeadlineSmall,
      titleLarge: TextStyles.darkTitleLarge,
      titleMedium: TextStyles.darkTitleMedium,
      titleSmall: TextStyles.darkTitleSmall,
      bodyLarge: TextStyles.darkBodyLarge,
      bodyMedium: TextStyles.darkBodyMedium,
      bodySmall: TextStyles.darkBodySmall,
      labelLarge: TextStyles.darkLabelLarge,
      labelMedium: TextStyles.darkLabelMedium,
      labelSmall: TextStyles.darkLabelSmall,
    ),
    
    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1E1E1E),
      foregroundColor: Colors.white,
      elevation: Dimens.appBarElevation,
      centerTitle: true,
      titleTextStyle: TextStyles.h6.copyWith(color: Colors.white),
      toolbarTextStyle: TextStyles.bodyLarge.copyWith(color: Colors.white),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    
    // Champs de saisie
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF2D2D2D),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: Color(0xFF444444)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: Color(0xFF444444)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Dimens.inputRadius),
        borderSide: const BorderSide(color: ColorPalette.error, width: 2),
      ),
      contentPadding: const EdgeInsets.all(Dimens.inputPadding),
      hintStyle: TextStyles.bodyMedium.copyWith(color: Colors.white54),
      labelStyle: TextStyles.labelLarge.copyWith(color: Colors.white70),
      errorStyle: TextStyles.bodySmall.copyWith(color: ColorPalette.error),
      floatingLabelStyle: TextStyle(color: ColorPalette.primary),
    ),
    
    // Cartes
    cardTheme: CardTheme(
      color: const Color(0xFF1E1E1E),
      elevation: Dimens.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.cardRadius),
      ),
      margin: const EdgeInsets.all(Dimens.cardMargin),
    ),
    
    // Dialogues
    dialogTheme: DialogTheme(
      backgroundColor: const Color(0xFF2D2D2D),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.dialogRadius),
      ),
      titleTextStyle: TextStyles.h5.copyWith(color: Colors.white),
      contentTextStyle: TextStyles.bodyMedium.copyWith(color: Colors.white70),
    ),
    
    // Puces
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFF2D2D2D),
      selectedColor: ColorPalette.primary,
      disabledColor: const Color(0xFF555555),
      labelStyle: TextStyles.labelMedium.copyWith(color: Colors.white),
      secondaryLabelStyle: TextStyles.labelMedium.copyWith(color: Colors.white),
      padding: const EdgeInsets.symmetric(
        horizontal: Dimens.spaceS,
        vertical: Dimens.spaceXS,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.chipRadius),
      ),
      side: BorderSide.none,
      checkmarkColor: Colors.white,
    ),
    
    // Séparateurs
    dividerTheme: const DividerThemeData(
      color: Color(0xFF333333),
      thickness: Dimens.dividerThickness,
      space: Dimens.dividerSpace,
    ),
    
    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF2D2D2D),
      contentTextStyle: TextStyles.bodyMedium.copyWith(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimens.snackbarRadius),
      ),
      elevation: Dimens.elevationMedium,
    ),
    
    // Barre de navigation inférieure
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color(0xFF1E1E1E),
      selectedItemColor: ColorPalette.primary,
      unselectedItemColor: const Color(0xFF888888),
      selectedLabelStyle: TextStyles.labelSmall.copyWith(color: ColorPalette.primary),
      unselectedLabelStyle: TextStyles.labelSmall.copyWith(color: const Color(0xFF888888)),
      showSelectedLabels: true,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: Dimens.bottomNavElevation,
    ),
    
    // Autres configurations
    useMaterial3: true,
    brightness: Brightness.dark,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    scaffoldBackgroundColor: const Color(0xFF121212),
    dividerColor: const Color(0xFF333333),
    highlightColor: ColorPalette.primary.withOpacity(0.1),
    splashColor: ColorPalette.primary.withOpacity(0.2),
  );
  
  // Méthodes utilitaires
  static ThemeData getTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme : lightTheme;
  }
  
  static Color getStatusColor(String status, {bool isDarkMode = false}) {
    return ColorPalette.getStatusColor(status);
  }
  
  static Color getStatusLightColor(String status, {bool isDarkMode = false}) {
    return ColorPalette.getStatusLightColor(status);
  }
  
  static TextStyle getStatusTextStyle(String status, {bool isDarkMode = false}) {
    return TextStyles.getStatusTextStyle(status, isDarkMode: isDarkMode);
  }
}