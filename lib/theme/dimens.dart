// lib/constants/dimens.dart
import 'package:flutter/material.dart';

class Dimens {
  // Spacing
  static const double spaceXXS = 2.0;
  static const double spaceXS = 4.0;
  static const double spaceS = 8.0;
  static const double spaceM = 16.0;
  static const double spaceL = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  static const double spaceXXXL = 64.0;
  
  // Border radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 32.0;
  static const double radiusRound = 50.0;
  
  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationVeryHigh = 12.0;
  
  // Button
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 48.0;
  static const double buttonHeightLarge = 56.0;
  static const double buttonPaddingHorizontal = 24.0;
  static const double buttonPaddingVertical = 12.0;
  static const double buttonRadius = radiusM;
  static const double buttonElevation = elevationLow;
  static const double buttonMinHeight = buttonHeightMedium;
  
  // Input field
  static const double inputHeight = 48.0;
  static const double inputBorderWidth = 1.0;
  static const double inputRadius = radiusS;
  static const double inputPadding = 16.0;
  
  // Card
  static const double cardPadding = 16.0;
  static const double cardRadius = radiusM;
  static const double cardElevation = elevationLow;
  static const double cardMargin = 8.0;
  
  // App bar
  static const double appBarHeight = 56.0;
  static const double appBarElevation = elevationMedium;
  
  // Bottom navigation
  static const double bottomNavHeight = 56.0;
  static const double bottomNavElevation = elevationMedium;
  
  // Icon sizes
  static const double iconSizeXXS = 12.0;
  static const double iconSizeXS = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;
  static const double iconSizeXXXL = 96.0;
  
  // Avatar sizes
  static const double avatarSizeXS = 24.0;
  static const double avatarSizeS = 32.0;
  static const double avatarSizeM = 40.0;
  static const double avatarSizeL = 56.0;
  static const double avatarSizeXL = 72.0;
  static const double avatarSizeXXL = 96.0;
  
  // Divider
  static const double dividerThickness = 1.0;
  static const double dividerSpace = 16.0;
  
  // Chip
  static const double chipPadding = 8.0;
  static const double chipRadius = 20.0;
  static const double chipHeight = 32.0;
  static const double chipSpacing = 4.0;
  
  // Dialog
  static const double dialogRadius = radiusM;
  static const double dialogPadding = 24.0;
  
  // Snackbar
  static const double snackbarRadius = radiusS;
  static const double snackbarElevation = elevationMedium;
  
  // Floating Action Button
  static const double fabRadius = radiusRound;
  static const double fabElevation = elevationMedium;
  static const double fabSize = 56.0;
  static const double fabSmallSize = 40.0;
  
  // Tab Bar
  static const double tabBarHeight = 48.0;
  static const double tabBarIndicatorHeight = 2.0;
  
  // List items
  static const double listItemHeight = 56.0;
  static const double listItemHeightSmall = 48.0;
  static const double listItemHeightLarge = 72.0;
  
  // Grid items
  static const double gridSpacing = 8.0;
  static const double gridItemRadius = radiusS;
  
  // Progress indicators
  static const double progressIndicatorSizeSmall = 24.0;
  static const double progressIndicatorSizeMedium = 36.0;
  static const double progressIndicatorSizeLarge = 48.0;
  
  // App-specific dimensions
  static const double defenseCardHeight = 120.0;
  static const double roomCardHeight = 100.0;
  static const double studentCardHeight = 80.0;
  static const double juryCardHeight = 96.0;
  
  // Calendar
  static const double calendarHeaderHeight = 60.0;
  static const double calendarEventHeight = 40.0;
  static const double calendarTimeSlotHeight = 60.0;
  
  // File upload
  static const double fileUploadHeight = 120.0;
  static const double fileIconSize = 48.0;
  
  // Profile
  static const double profileImageSize = 120.0;
  static const double profileHeaderHeight = 180.0;
  
  // Responsive breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  static const double desktopBreakpoint = 1200.0;
  
  // Helper methods
  static EdgeInsets get pagePadding => const EdgeInsets.all(spaceM);
  static EdgeInsets get cardPaddingAll => const EdgeInsets.all(cardPadding);
  static EdgeInsets get inputPaddingAll => const EdgeInsets.all(inputPadding);
  static EdgeInsets get dialogPaddingAll => const EdgeInsets.all(dialogPadding);
  
  static BorderRadius get borderRadiusSmall => BorderRadius.circular(radiusS);
  static BorderRadius get borderRadiusMedium => BorderRadius.circular(radiusM);
  static BorderRadius get borderRadiusLarge => BorderRadius.circular(radiusL);
  static BorderRadius get borderRadiusRound => BorderRadius.circular(radiusRound);
  
  static double responsiveWidth(double width, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < mobileBreakpoint) {
      return width * 0.9;
    } else if (screenWidth < tabletBreakpoint) {
      return width * 0.8;
    } else {
      return width * 0.6;
    }
  }
}